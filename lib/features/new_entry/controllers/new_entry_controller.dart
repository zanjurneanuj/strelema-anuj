import 'package:flutter/widgets.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:speech_to_text/speech_recognition_result.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../../core/services/connectivity_service.dart';
import '../../../core/utils/mobile_number_formatter.dart';
import '../../../core/utils/snackbars.dart';
import '../../../core/utils/validators.dart';
import '../../home/controllers/home_controller.dart';
import '../../home/models/client_model.dart';
import '../../home/models/ward_model.dart';
import '../models/grievance_model.dart';
import '../repositories/grievance_repository.dart';
import '../services/photo_service.dart';

enum EntryField { name, mobile, client, ward, category, sentiment }

class NewEntryController extends GetxController {
  NewEntryController(
    this._home,
    this._repository,
    this._photos,
    this._connectivity,
  );

  final HomeController _home;
  final GrievanceRepository _repository;
  final PhotoService _photos;
  final ConnectivityService _connectivity;
  final SpeechToText _speech = SpeechToText();

  static const int maxPhotos = 3;
  static const int notesLimit = 500;

  final scrollController = ScrollController();
  final nameController = TextEditingController();
  final mobileController = TextEditingController();
  final notesController = TextEditingController();
  final nameFocus = FocusNode();
  final mobileFocus = FocusNode();

  final RxString name = ''.obs;
  final RxString mobile = ''.obs;
  final RxString notes = ''.obs;
  final RxnString clientId = RxnString();
  final RxnString wardId = RxnString();
  final Rxn<GrievanceCategory> category = Rxn<GrievanceCategory>();
  final Rxn<Sentiment> sentiment = Rxn<Sentiment>();
  final Rx<GrievancePriority> priority = GrievancePriority.medium.obs;
  final RxBool priorityManual = false.obs;
  final RxList<GrievancePhoto> photos = <GrievancePhoto>[].obs;
  final RxString localId = ''.obs;
  final Rxn<DateTime> draftSavedAt = Rxn<DateTime>();
  final RxBool submitted = false.obs;
  final RxSet<EntryField> touched = <EntryField>{}.obs;
  final RxBool isSaving = false.obs;
  final RxBool isAddingPhoto = false.obs;
  final RxBool isListening = false.obs;

  final RxInt _changes = 0.obs;
  final List<Worker> _workers = [];
  bool _restoring = false;
  String _spokenBase = '';

  bool get isOnline => _connectivity.isOnline.value;

  String get fieldWorker => _home.user.value?.name ?? 'Guest';

  List<ClientModel> get clients => _home.clients;

  ClientModel? get selectedClient =>
      clients.firstWhereOrNull((c) => c.id == clientId.value);

  List<WardModel> get wards => selectedClient?.wards ?? const [];

  WardModel? get selectedWard =>
      wards.firstWhereOrNull((w) => w.id == wardId.value);

  GrievancePriority get suggestedPriority =>
      suggestPriority(category.value, sentiment.value);

  int get photoBytes => photos.fold(0, (sum, p) => sum + p.bytes);

  Map<EntryField, String> get errors {
    final nameError = Validators.citizenName(name.value);
    final mobileError = Validators.mobile(mobile.value);
    return {
      EntryField.name: ?nameError,
      EntryField.mobile: ?mobileError,
      if (selectedClient == null) EntryField.client: 'Please select a client',
      if (selectedWard == null) EntryField.ward: 'Please select a ward',
      if (category.value == null)
        EntryField.category: 'Please choose an issue category',
      if (sentiment.value == null)
        EntryField.sentiment: 'Please choose the citizen sentiment',
    };
  }

  String? errorFor(EntryField field) {
    if (!submitted.value && !touched.contains(field)) return null;
    return errors[field];
  }

  bool get canSaveOffline =>
      !isSaving.value && !(submitted.value && errors.isNotEmpty);

  @override
  void onInit() {
    super.onInit();
    _bindText(nameController, name);
    _bindText(notesController, notes);
    _bindText(mobileController, mobile, MobileNumberFormatter.digits);
    _touchOnBlur(nameFocus, EntryField.name, name);
    _touchOnBlur(mobileFocus, EntryField.mobile, mobile);
    _workers.addAll([
      debounce(
        _changes,
        (_) => _saveDraft(),
        time: const Duration(milliseconds: 600),
      ),
      ever(_home.clients, (_) => _ensureClient()),
      ever(_home.selectedClientId, _followDashboardClient),
    ]);
    _restoreDraft();
  }

  void _bindText(
    TextEditingController controller,
    RxString target, [
    String Function(String)? transform,
  ]) {
    controller.addListener(() {
      final value = transform == null
          ? controller.text
          : transform(controller.text);
      if (target.value == value) return;
      target.value = value;
      _markChanged();
    });
  }

  void _touchOnBlur(FocusNode node, EntryField field, RxString value) {
    node.addListener(() {
      if (!node.hasFocus && value.value.isNotEmpty) touched.add(field);
    });
  }

  void _markChanged() {
    if (!_restoring) _changes.value++;
  }

  Future<void> _restoreDraft() async {
    final draft = await _repository.loadDraft();
    if (draft != null) {
      _restoring = true;
      nameController.text = draft.citizenName;
      mobileController.text = MobileNumberFormatter.format(draft.mobile);
      notesController.text = draft.notes;
      clientId.value = draft.clientId;
      wardId.value = draft.wardId;
      category.value = draft.category;
      sentiment.value = draft.sentiment;
      priority.value = draft.priority;
      priorityManual.value = draft.priorityManual;
      photos.assignAll(draft.photos);
      localId.value = draft.localId;
      draftSavedAt.value = draft.savedAt;
      if (draft.citizenName.isNotEmpty) touched.add(EntryField.name);
      if (draft.mobile.isNotEmpty) touched.add(EntryField.mobile);
      _restoring = false;
    }
    await _ensureClient();
    if (localId.value.isEmpty) await _refreshLocalId();
  }

  void _followDashboardClient(String id) {
    if (hasInput || id.isEmpty || clientId.value == id) return;
    clientId.value = id;
    wardId.value = null;
    _refreshLocalId();
  }

  Future<void> _ensureClient() async {
    if (selectedClient != null) {
      if (localId.value.isEmpty) await _refreshLocalId();
      return;
    }
    if (clients.isEmpty) return;
    clientId.value = (_home.selectedClient ?? clients.first).id;
    wardId.value = null;
    await _refreshLocalId();
  }

  Future<void> _refreshLocalId() async {
    final client = selectedClient;
    if (client == null) return;
    localId.value = await _repository.nextLocalId(
      client.initials,
      DateTime.now(),
    );
  }

  void selectClient(String id) {
    if (clientId.value == id) return;
    clientId.value = id;
    wardId.value = null;
    _refreshLocalId();
    _markChanged();
  }

  void selectWard(String id) {
    wardId.value = id;
    _markChanged();
  }

  void selectCategory(GrievanceCategory value) {
    category.value = value;
    _applySuggestedPriority();
    _markChanged();
  }

  void selectSentiment(Sentiment value) {
    sentiment.value = value;
    _applySuggestedPriority();
    _markChanged();
  }

  void _applySuggestedPriority() {
    if (!priorityManual.value) priority.value = suggestedPriority;
  }

  void selectPriority(GrievancePriority value) {
    priority.value = value;
    priorityManual.value = value != suggestedPriority;
    _markChanged();
  }

  void useSuggestedPriority() => selectPriority(suggestedPriority);

  Future<void> addPhotos(ImageSource source) async {
    final remaining = maxPhotos - photos.length;
    if (remaining <= 0 || isAddingPhoto.value) return;
    isAddingPhoto.value = true;
    try {
      final added = await _photos.pick(source, remaining);
      if (added.isEmpty) return;
      photos.addAll(added.take(remaining));
      _markChanged();
    } catch (_) {
      Snackbars.error(
        source == ImageSource.camera
            ? 'Could not open the camera.'
            : 'Could not open the gallery.',
      );
    } finally {
      isAddingPhoto.value = false;
    }
  }

  void removePhoto(GrievancePhoto photo) {
    photos.remove(photo);
    _photos.delete(photo);
    _markChanged();
  }

  Future<void> toggleVoiceInput() async {
    if (isListening.value) {
      await _speech.stop();
      isListening.value = false;
      return;
    }
    final available = await _speech.initialize(
      onStatus: (status) {
        if (status == SpeechToText.doneStatus ||
            status == SpeechToText.notListeningStatus) {
          isListening.value = false;
        }
      },
      onError: (_) => isListening.value = false,
    );
    if (!available) {
      Snackbars.error('Voice input is not available on this device.');
      return;
    }
    _spokenBase = notesController.text.trim();
    isListening.value = true;
    await _speech.listen(
      onResult: _onSpeechResult,
      listenOptions: SpeechListenOptions(
        listenMode: ListenMode.dictation,
        partialResults: true,
        cancelOnError: true,
      ),
    );
  }

  void _onSpeechResult(SpeechRecognitionResult result) {
    final text = [
      _spokenBase,
      result.recognizedWords,
    ].where((s) => s.isNotEmpty).join(' ');
    final limited = text.length > notesLimit
        ? text.substring(0, notesLimit)
        : text;
    notesController.value = TextEditingValue(
      text: limited,
      selection: TextSelection.collapsed(offset: limited.length),
    );
  }

  bool get hasInput =>
      name.value.isNotEmpty ||
      mobile.value.isNotEmpty ||
      notes.value.isNotEmpty ||
      wardId.value != null ||
      category.value != null ||
      sentiment.value != null ||
      photos.isNotEmpty;

  Future<void> _saveDraft() async {
    if (isSaving.value) return;
    if (!hasInput) {
      await _repository.clearDraft();
      draftSavedAt.value = null;
      return;
    }
    final now = DateTime.now();
    await _repository.saveDraft(
      GrievanceDraft(
        localId: localId.value,
        clientId: clientId.value,
        wardId: wardId.value,
        citizenName: name.value,
        mobile: mobile.value,
        category: category.value,
        sentiment: sentiment.value,
        priority: priority.value,
        priorityManual: priorityManual.value,
        photos: photos.toList(),
        notes: notes.value,
        savedAt: now,
      ),
    );
    draftSavedAt.value = now;
  }

  Future<GrievanceModel?> saveOffline() => _save(keepPlace: false);

  Future<void> saveAndNew() async {
    final saved = await _save(keepPlace: true);
    if (saved != null) {
      Snackbars.success('${saved.localId} saved on this device.');
    }
  }

  Future<GrievanceModel?> _save({required bool keepPlace}) async {
    if (isSaving.value) return null;
    submitted.value = true;
    if (errors.isNotEmpty) {
      if (scrollController.hasClients) {
        scrollController.animateTo(
          0,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
      return null;
    }

    isSaving.value = true;
    try {
      final client = selectedClient!;
      final ward = selectedWard!;
      final saved = await _repository.save(
        GrievanceModel(
          localId: localId.value,
          clientId: client.id,
          clientName: client.name,
          wardId: ward.id,
          wardName: ward.name,
          citizenName: name.value.trim(),
          mobile: mobile.value,
          category: category.value!,
          sentiment: sentiment.value!,
          priority: priority.value,
          photos: photos.toList(),
          notes: notes.value.trim(),
          fieldWorker: fieldWorker,
          status: SyncStatus.pending,
          createdAt: DateTime.now(),
        ),
        client.initials,
      );
      await _repository.clearDraft();
      _home.refreshPendingCount();
      await _reset(clientId: client.id, wardId: keepPlace ? ward.id : null);
      return saved;
    } catch (_) {
      Snackbars.error(
        'Could not save this entry. Your draft is still on the device.',
      );
      return null;
    } finally {
      isSaving.value = false;
    }
  }

  Future<void> _reset({String? clientId, String? wardId}) async {
    _restoring = true;
    nameController.clear();
    mobileController.clear();
    notesController.clear();
    this.clientId.value = clientId ?? _home.selectedClient?.id;
    this.wardId.value = wardId;
    category.value = null;
    sentiment.value = null;
    priority.value = GrievancePriority.medium;
    priorityManual.value = false;
    photos.clear();
    draftSavedAt.value = null;
    submitted.value = false;
    touched.clear();
    _restoring = false;
    await _ensureClient();
    await _refreshLocalId();
  }

  Future<void> discardDraft() async {
    for (final photo in photos) {
      _photos.delete(photo);
    }
    await _repository.clearDraft();
    await _reset();
  }

  void goToDashboard() => _home.onTabSelected(0);

  void viewSyncQueue() {
    Get.back();
    _home.onTabSelected(2);
  }

  void addAnother() => Get.back();

  @override
  void onClose() {
    for (final worker in _workers) {
      worker.dispose();
    }
    _speech.cancel();
    scrollController.dispose();
    nameController.dispose();
    mobileController.dispose();
    notesController.dispose();
    nameFocus.dispose();
    mobileFocus.dispose();
    super.onClose();
  }
}
