import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:just_audio/just_audio.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'dart:async';
import 'dart:math';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

void main() {
  runApp(const MeditMyApp());
}

class MeditMyApp extends StatelessWidget {
  const MeditMyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MeditMy',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const CustomSessionListPage(),
    );
  }
}

class CustomSessionConfig {
  const CustomSessionConfig({
    required this.name,
    required this.preparationSeconds,
    required this.duration,
    required this.startSoundFileName,
    required this.startSoundFilePath,
    required this.backgroundMusicFileName,
    required this.backgroundMusicFilePath,
    required this.endSoundFileName,
    required this.endSoundFilePath,
    required this.regularBells,
    required this.irregularBells,
    required this.regularBellSoundFileName,
    required this.regularBellSoundFilePath,
    required this.irregularBellSoundFileName,
    required this.irregularBellSoundFilePath,
    this.bellVolume = 1.0,
    this.backgroundVolume = 1.0,
    this.endVolume = 1.0,
  });

  final String name;
  final int preparationSeconds;
  final Duration duration;
  final String? startSoundFileName;
  final String? startSoundFilePath;
  final String? backgroundMusicFileName;
  final String? backgroundMusicFilePath;
  final String? endSoundFileName;
  final String? endSoundFilePath;
  final List<Duration> regularBells;
  final List<Duration> irregularBells;
  final String? regularBellSoundFileName;
  final String? regularBellSoundFilePath;
  final String? irregularBellSoundFileName;
  final String? irregularBellSoundFilePath;
  final double bellVolume;
  final double backgroundVolume;
  final double endVolume;

  Map<String, dynamic> toJson() => {
    'name': name,
    'preparationSeconds': preparationSeconds,
    'duration': duration.inSeconds,
    'startSoundFileName': startSoundFileName,
    'startSoundFilePath': startSoundFilePath,
    'backgroundMusicFileName': backgroundMusicFileName,
    'backgroundMusicFilePath': backgroundMusicFilePath,
    'endSoundFileName': endSoundFileName,
    'endSoundFilePath': endSoundFilePath,
    'regularBells': regularBells.map((e) => e.inSeconds).toList(),
    'irregularBells': irregularBells.map((e) => e.inSeconds).toList(),
    'regularBellSoundFileName': regularBellSoundFileName,
    'regularBellSoundFilePath': regularBellSoundFilePath,
    'irregularBellSoundFileName': irregularBellSoundFileName,
    'irregularBellSoundFilePath': irregularBellSoundFilePath,
    'bellVolume': bellVolume,
    'backgroundVolume': backgroundVolume,
    'endVolume': endVolume,
  };

  factory CustomSessionConfig.fromJson(Map<String, dynamic> json) {
    return CustomSessionConfig(
      name: json['name'] as String? ?? 'Untitled',
      preparationSeconds: json['preparationSeconds'] as int? ?? 0,
      duration: Duration(seconds: json['duration'] as int? ?? 0),
      startSoundFileName: json['startSoundFileName'] as String?,
      startSoundFilePath: json['startSoundFilePath'] as String?,
      backgroundMusicFileName: json['backgroundMusicFileName'] as String?,
      backgroundMusicFilePath: json['backgroundMusicFilePath'] as String?,
      endSoundFileName: json['endSoundFileName'] as String?,
      endSoundFilePath: json['endSoundFilePath'] as String?,
      regularBells:
          (json['regularBells'] as List<dynamic>?)
              ?.map((e) => Duration(seconds: e as int))
              .toList() ??
          [],
      irregularBells:
          (json['irregularBells'] as List<dynamic>?)
              ?.map((e) => Duration(seconds: e as int))
              .toList() ??
          [],
      regularBellSoundFileName: json['regularBellSoundFileName'] as String?,
      regularBellSoundFilePath: json['regularBellSoundFilePath'] as String?,
      irregularBellSoundFileName: json['irregularBellSoundFileName'] as String?,
      irregularBellSoundFilePath: json['irregularBellSoundFilePath'] as String?,
      bellVolume: (json['bellVolume'] as num?)?.toDouble() ?? 1.0,
      backgroundVolume: (json['backgroundVolume'] as num?)?.toDouble() ?? 1.0,
      endVolume: (json['endVolume'] as num?)?.toDouble() ?? 1.0,
    );
  }
}

class CustomSessionListPage extends StatefulWidget {
  const CustomSessionListPage({super.key});

  @override
  State<CustomSessionListPage> createState() => _CustomSessionListPageState();
}

class _CustomSessionListPageState extends State<CustomSessionListPage> {
  final List<CustomSessionConfig> _sessions = <CustomSessionConfig>[];
  static const String _prefsKey = 'custom_sessions';

  @override
  void initState() {
    super.initState();
    _loadSessions();
  }

  Future<void> _loadSessions() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String>? sessionsJson = prefs.getStringList(_prefsKey);
    if (sessionsJson != null) {
      setState(() {
        _sessions.clear();
        _sessions.addAll(
          sessionsJson.map(
            (e) => CustomSessionConfig.fromJson(
              jsonDecode(e) as Map<String, dynamic>,
            ),
          ),
        );
      });
    }
  }

  Future<void> _saveSessions() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> sessionsJson = _sessions
        .map((e) => jsonEncode(e.toJson()))
        .toList();
    await prefs.setStringList(_prefsKey, sessionsJson);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Custom Sessions')),
      body: _sessions.isEmpty
          ? const Center(
              child: Text('No custom sessions yet.\nTap + to add one.'),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: _sessions.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (BuildContext context, int index) {
                final CustomSessionConfig session = _sessions[index];
                return Slidable(
                  key: ObjectKey(session),
                  startActionPane: ActionPane(
                    motion: const ScrollMotion(),
                    extentRatio: 0.55,
                    children: [
                      CustomSlidableAction(
                        onPressed: (context) => _showSessionInfo(session),
                        backgroundColor: Colors.transparent,
                        padding: EdgeInsets.zero,
                        child: Container(
                          margin: const EdgeInsets.only(right: 8),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade400,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          alignment: Alignment.center,
                          child: const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.info_outline, color: Colors.white),
                              SizedBox(height: 4),
                              Text(
                                'Info',
                                style: TextStyle(color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                      ),
                      CustomSlidableAction(
                        onPressed: (context) => _editSession(index, session),
                        backgroundColor: Colors.transparent,
                        padding: EdgeInsets.zero,
                        child: Container(
                          margin: const EdgeInsets.only(right: 8),
                          decoration: BoxDecoration(
                            color: Colors.orange.shade400,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          alignment: Alignment.center,
                          child: const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.edit, color: Colors.white),
                              SizedBox(height: 4),
                              Text(
                                'Edit',
                                style: TextStyle(color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  endActionPane: ActionPane(
                    motion: const ScrollMotion(),
                    extentRatio: 0.28,
                    children: [
                      CustomSlidableAction(
                        onPressed: (context) => _deleteSession(index),
                        backgroundColor: Colors.transparent,
                        padding: EdgeInsets.zero,
                        child: Container(
                          margin: const EdgeInsets.only(left: 8),
                          decoration: BoxDecoration(
                            color: Colors.red.shade400,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          alignment: Alignment.center,
                          child: const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.delete_outline, color: Colors.white),
                              SizedBox(height: 4),
                              Text(
                                'Delete',
                                style: TextStyle(color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  child: Card(
                    elevation: 0,
                    color: Theme.of(
                      context,
                    ).colorScheme.surfaceContainerHighest.withOpacity(0.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(
                        color: Theme.of(
                          context,
                        ).colorScheme.outlineVariant.withOpacity(0.5),
                      ),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(16),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (BuildContext context) =>
                                ActiveSessionPage(session: session),
                          ),
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Theme.of(
                                  context,
                                ).colorScheme.primaryContainer,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.self_improvement,
                                color: Theme.of(
                                  context,
                                ).colorScheme.onPrimaryContainer,
                                size: 28,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    session.name,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium
                                        ?.copyWith(fontWeight: FontWeight.bold),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${_formatDuration(session.duration)} • Prep ${session.preparationSeconds}s',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.onSurfaceVariant,
                                        ),
                                  ),
                                  if (session.regularBells.isNotEmpty ||
                                      session.irregularBells.isNotEmpty) ...[
                                    const SizedBox(height: 4),
                                    Text(
                                      'Bells: ${session.regularBells.length} Reg, ${session.irregularBells.length} Irreg',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onSurfaceVariant
                                                .withOpacity(0.8),
                                          ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            IconButton(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (BuildContext context) =>
                                        ActiveSessionPage(session: session),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.play_circle_fill),
                              color: Theme.of(context).colorScheme.primary,
                              iconSize: 44,
                              tooltip: 'Start session',
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addCustomSession,
        shape: const CircleBorder(),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _deleteSession(int index) {
    setState(() {
      _sessions.removeAt(index);
    });
    _saveSessions();
  }

  Future<void> _addCustomSession() async {
    final CustomSessionConfig? result = await Navigator.of(context).push(
      MaterialPageRoute<CustomSessionConfig>(
        builder: (BuildContext context) => const CustomSessionPage(),
      ),
    );

    if (result == null) {
      return;
    }

    setState(() {
      _sessions.add(result);
    });
    _saveSessions();
  }

  Future<void> _editSession(int index, CustomSessionConfig session) async {
    final CustomSessionConfig? result = await Navigator.of(context).push(
      MaterialPageRoute<CustomSessionConfig>(
        builder: (BuildContext context) =>
            CustomSessionPage(sessionToEdit: session),
      ),
    );

    if (result == null) {
      return;
    }

    setState(() {
      _sessions[index] = result;
    });
    _saveSessions();
  }

  void _showSessionInfo(CustomSessionConfig session) {
    showDialog<void>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(session.name),
          content: SingleChildScrollView(
            child: ListBody(
              children: <Widget>[
                Text('Duration: ${_formatDuration(session.duration)}'),
                Text('Preparation: ${session.preparationSeconds} seconds'),
                const SizedBox(height: 8),
                Text('Regular Bells: ${session.regularBells.length}'),
                Text('Irregular Bells: ${session.irregularBells.length}'),
              ],
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Close'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  String _formatDuration(Duration value) {
    final int totalSeconds = value.inSeconds;
    final int hours = totalSeconds ~/ 3600;
    final int minutes = (totalSeconds % 3600) ~/ 60;
    final int seconds = totalSeconds % 60;
    return '${_pad(hours)}:${_pad(minutes)}:${_pad(seconds)}';
  }

  String _pad(int value) => value.toString().padLeft(2, '0');
}

class CustomSessionPage extends StatefulWidget {
  const CustomSessionPage({super.key, this.sessionToEdit});

  final CustomSessionConfig? sessionToEdit;

  @override
  State<CustomSessionPage> createState() => _CustomSessionPageState();
}

class _CustomSessionPageState extends State<CustomSessionPage> {
  final TextEditingController _nameController = TextEditingController();
  int _preparationSeconds = 10;
  Duration _duration = const Duration(minutes: 20);
  final AudioPlayer _previewPlayer = AudioPlayer();

  String? _startSoundFileName;
  String? _startSoundFilePath;
  String? _backgroundMusicFileName;
  String? _backgroundMusicFilePath;
  String? _endSoundFileName;
  String? _endSoundFilePath;
  String? _regularBellSoundFileName;
  String? _regularBellSoundFilePath;
  String? _irregularBellSoundFileName;
  String? _irregularBellSoundFilePath;

  double _bellVolume = 1.0;
  double _backgroundVolume = 1.0;
  double _endVolume = 1.0;

  final List<Duration> _regularBells = <Duration>[];
  final List<Duration> _irregularBells = <Duration>[];

  @override
  void initState() {
    super.initState();
    if (widget.sessionToEdit != null) {
      final s = widget.sessionToEdit!;
      _nameController.text = s.name;
      _preparationSeconds = s.preparationSeconds;
      _duration = s.duration;
      _startSoundFileName = s.startSoundFileName;
      _startSoundFilePath = s.startSoundFilePath;
      _backgroundMusicFileName = s.backgroundMusicFileName;
      _backgroundMusicFilePath = s.backgroundMusicFilePath;
      _endSoundFileName = s.endSoundFileName;
      _endSoundFilePath = s.endSoundFilePath;
      _regularBellSoundFileName = s.regularBellSoundFileName;
      _regularBellSoundFilePath = s.regularBellSoundFilePath;
      _irregularBellSoundFileName = s.irregularBellSoundFileName;
      _irregularBellSoundFilePath = s.irregularBellSoundFilePath;
      _bellVolume = s.bellVolume;
      _backgroundVolume = s.backgroundVolume;
      _endVolume = s.endVolume;
      _regularBells.addAll(s.regularBells);
      _irregularBells.addAll(s.irregularBells);
    }
  }

  @override
  void dispose() {
    _previewPlayer.dispose();
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.sessionToEdit == null
              ? 'Create Custom Session'
              : 'Edit Session',
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Custom Session',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 8),
          Text(
            'Create your meditation practice your way.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Session Name',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      hintText: 'e.g. Morning Focus',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          _SecondsFieldCard(
            title: 'Preparation Time (sec)',
            seconds: _preparationSeconds,
            onPick: () => _pickSeconds((int value) {
              setState(() {
                _preparationSeconds = value;
              });
            }),
          ),
          const SizedBox(height: 16),
          _DurationFieldCard(
            title: 'Duration',
            duration: _duration,
            onPick: () => _pickDuration((Duration value) {
              setState(() {
                _duration = value;
              });
            }),
          ),
          const SizedBox(height: 16),
          _BellSectionCard(
            title: 'Bell - Regular',
            subtitle: 'Play repeatedly at every set interval. Unlimited items.',
            items: _regularBells,
            onAdd: () => _addBellTime(_regularBells),
            onRemove: (int index) {
              setState(() {
                _regularBells.removeAt(index);
              });
            },
          ),
          const SizedBox(height: 16),
          _BellSectionCard(
            title: 'Bell - Irregular',
            subtitle:
                'Play one random bell within each set window. Unlimited items.',
            items: _irregularBells,
            onAdd: () => _addBellTime(_irregularBells),
            onRemove: (int index) {
              setState(() {
                _irregularBells.removeAt(index);
              });
            },
          ),
          const SizedBox(height: 16),
          _VolumeControlCard(
            title: 'Volumes',
            bellVolume: _bellVolume,
            backgroundVolume: _backgroundVolume,
            endVolume: _endVolume,
            onBellVolumeChanged: (v) => setState(() => _bellVolume = v),
            onBackgroundVolumeChanged: (v) => setState(() => _backgroundVolume = v),
            onEndVolumeChanged: (v) => setState(() => _endVolume = v),
            onPreviewBell: () => _previewAudio(_regularBellSoundFilePath ?? 'asset:assets/audio/bell.mp3', 'Bell', volume: _bellVolume),
            onPreviewBackground: () => _previewAudio(_backgroundMusicFilePath ?? 'asset:assets/audio/background.mp3', 'Music', volume: _backgroundVolume),
            onPreviewEnd: () => _previewAudio(_endSoundFilePath ?? 'asset:assets/audio/finish.mp3', 'End Session', volume: _endVolume),
          ),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: _saveSession,
            icon: const Icon(Icons.save_rounded),
            label: const Text('Save Custom Session'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
          ),
        ],
      ),
    );
  }

  void _saveSession() {
    final String sessionName = _nameController.text.trim();
    if (sessionName.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter session name')),
      );
      return;
    }

    if (_duration.inSeconds <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Duration must be greater than 0')),
      );
      return;
    }

    Navigator.of(context).pop(
      CustomSessionConfig(
        name: sessionName,
        preparationSeconds: _preparationSeconds,
        duration: _duration,
        startSoundFileName: 'bell.mp3',
        startSoundFilePath: 'asset:assets/audio/bell.mp3',
        backgroundMusicFileName: 'background.mp3',
        backgroundMusicFilePath: 'asset:assets/audio/background.mp3',
        endSoundFileName: 'finish.mp3',
        endSoundFilePath: 'asset:assets/audio/finish.mp3',
        regularBells: List<Duration>.from(_regularBells),
        irregularBells: List<Duration>.from(_irregularBells),
        regularBellSoundFileName: 'bell.mp3',
        regularBellSoundFilePath: 'asset:assets/audio/bell.mp3',
        irregularBellSoundFileName: 'bell.mp3',
        irregularBellSoundFilePath: 'asset:assets/audio/bell.mp3',
        bellVolume: _bellVolume,
        backgroundVolume: _backgroundVolume,
        endVolume: _endVolume,
      ),
    );
  }

  Future<void> _pickAudioFile(void Function(String?, String?) onPicked) async {
    final FilePickerResult? result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: <String>['mp3', 'wav', 'm4a', 'aac', 'caf'],
      allowMultiple: false,
    );

    if (result == null || result.files.isEmpty) {
      return;
    }
    final PlatformFile file = result.files.single;
    onPicked(file.name, file.path);
  }

  Future<void> _previewAudio(
    String? filePath,
    String label, {
    double volume = 1.0,
  }) async {
    if (filePath == null || filePath.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('No audio selected for $label')));
      return;
    }

    try {
      await _previewPlayer.stop();
      await _previewPlayer.setVolume(volume);
      if (filePath.startsWith('asset:')) {
        await _previewPlayer.setAsset(filePath.substring(6));
      } else {
        await _previewPlayer.setFilePath(filePath);
      }
      await _previewPlayer.seek(Duration.zero);
      await _previewPlayer.play();
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Cannot preview $label')));
    }
  }

  Future<void> _addBellTime(List<Duration> targetList) async {
    final Duration? value = await _showDurationPickerDialog(
      title: 'Set Bell Time',
      initial: Duration.zero,
      includeHours: true,
    );
    if (value == null || value.inSeconds <= 0) {
      return;
    }
    setState(() {
      targetList.add(value);
    });
  }

  Future<void> _pickSeconds(ValueChanged<int> onChanged) async {
    final Duration? value = await _showDurationPickerDialog(
      title: 'Preparation Time (sec)',
      initial: Duration(seconds: _preparationSeconds),
      includeHours: false,
    );
    if (value == null) {
      return;
    }
    onChanged(value.inSeconds);
  }

  Future<void> _pickDuration(ValueChanged<Duration> onChanged) async {
    final Duration? value = await _showDurationPickerDialog(
      title: 'Duration',
      initial: _duration,
      includeHours: true,
    );
    if (value == null) {
      return;
    }
    onChanged(value);
  }

  Future<Duration?> _showDurationPickerDialog({
    required String title,
    required Duration initial,
    required bool includeHours,
  }) async {
    int selectedHour = initial.inHours;
    int selectedMinute = includeHours ? initial.inMinutes % 60 : 0;
    int selectedSecond = includeHours
        ? initial.inSeconds % 60
        : initial.inSeconds;

    if (!includeHours && selectedSecond > 600) {
      selectedSecond = 600;
    }

    final Duration? result = await showDialog<Duration>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: SizedBox(
            height: 190,
            width: 280,
            child: StatefulBuilder(
              builder: (BuildContext context, StateSetter setModalState) {
                return Row(
                  children: [
                    if (includeHours)
                      Expanded(
                        child: _WheelColumn(
                          label: 'H',
                          value: selectedHour,
                          max: 23,
                          onChanged: (int value) {
                            setModalState(() {
                              selectedHour = value;
                            });
                          },
                        ),
                      ),
                    if (includeHours)
                      Expanded(
                        child: _WheelColumn(
                          label: 'M',
                          value: selectedMinute,
                          max: 59,
                          onChanged: (int value) {
                            setModalState(() {
                              selectedMinute = value;
                            });
                          },
                        ),
                      ),
                    Expanded(
                      child: _WheelColumn(
                        label: includeHours ? 'S' : 'SEC',
                        value: selectedSecond,
                        max: includeHours ? 59 : 600,
                        onChanged: (int value) {
                          setModalState(() {
                            selectedSecond = value;
                          });
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final Duration duration = includeHours
                    ? Duration(
                        hours: selectedHour,
                        minutes: selectedMinute,
                        seconds: selectedSecond,
                      )
                    : Duration(seconds: selectedSecond);
                Navigator.of(context).pop(duration);
              },
              child: const Text('Confirm'),
            ),
          ],
        );
      },
    );

    return result;
  }
}

class _VolumeControlCard extends StatelessWidget {
  const _VolumeControlCard({
    required this.title,
    required this.bellVolume,
    required this.backgroundVolume,
    required this.endVolume,
    required this.onBellVolumeChanged,
    required this.onBackgroundVolumeChanged,
    required this.onEndVolumeChanged,
    required this.onPreviewBell,
    required this.onPreviewBackground,
    required this.onPreviewEnd,
  });

  final String title;
  final double bellVolume;
  final double backgroundVolume;
  final double endVolume;
  final ValueChanged<double> onBellVolumeChanged;
  final ValueChanged<double> onBackgroundVolumeChanged;
  final ValueChanged<double> onEndVolumeChanged;
  final VoidCallback onPreviewBell;
  final VoidCallback onPreviewBackground;
  final VoidCallback onPreviewEnd;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            _buildVolumeRow('Bell', bellVolume, onBellVolumeChanged, onPreviewBell),
            _buildVolumeRow('Music', backgroundVolume, onBackgroundVolumeChanged, onPreviewBackground),
            _buildVolumeRow('End', endVolume, onEndVolumeChanged, onPreviewEnd),
          ],
        ),
      ),
    );
  }

  Widget _buildVolumeRow(
    String label,
    double value,
    ValueChanged<double> onChanged,
    VoidCallback onPreview,
  ) {
    return Row(
      children: [
        SizedBox(width: 50, child: Text(label)),
        IconButton(
          icon: const Icon(Icons.play_circle_outline),
          onPressed: onPreview,
          tooltip: 'Preview',
        ),
        Expanded(
          child: Slider(
            value: value,
            min: 0.0,
            max: 1.0,
            onChanged: onChanged,
          ),
        ),
        SizedBox(width: 45, child: Text('${(value * 100).toInt()}%', textAlign: TextAlign.right)),
      ],
    );
  }
}

class _SecondsFieldCard extends StatelessWidget {
  const _SecondsFieldCard({
    required this.title,
    required this.seconds,
    required this.onPick,
  });

  final String title;
  final int seconds;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Selected Time'),
              subtitle: Text('$seconds sec'),
              trailing: OutlinedButton(
                onPressed: onPick,
                child: const Text('Select'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DurationFieldCard extends StatelessWidget {
  const _DurationFieldCard({
    required this.title,
    required this.duration,
    required this.onPick,
  });

  final String title;
  final Duration duration;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Selected Time'),
              subtitle: Text(_formatDuration(duration)),
              trailing: OutlinedButton(
                onPressed: onPick,
                child: const Text('Select'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDuration(Duration value) {
    final int totalSeconds = value.inSeconds;
    final int hours = totalSeconds ~/ 3600;
    final int minutes = (totalSeconds % 3600) ~/ 60;
    final int seconds = totalSeconds % 60;
    return '${_pad(hours)}:${_pad(minutes)}:${_pad(seconds)}';
  }

  String _pad(int value) => value.toString().padLeft(2, '0');
}

class _WheelColumn extends StatelessWidget {
  const _WheelColumn({
    required this.label,
    required this.value,
    required this.max,
    required this.onChanged,
  });

  final String label;
  final int value;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(label, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 8),
        Expanded(
          child: CupertinoPicker(
            itemExtent: 32,
            scrollController: FixedExtentScrollController(initialItem: value),
            onSelectedItemChanged: onChanged,
            children: List<Widget>.generate(
              max + 1,
              (int index) =>
                  Center(child: Text(index.toString().padLeft(2, '0'))),
            ),
          ),
        ),
      ],
    );
  }
}

class _AudioPickerCard extends StatelessWidget {
  const _AudioPickerCard({
    required this.title,
    required this.selectedFileName,
    required this.onPick,
    required this.onPreview,
  });

  final String title;
  final String? selectedFileName;
  final VoidCallback onPick;
  final VoidCallback onPreview;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  selectedFileName ?? 'No file selected',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    OutlinedButton.icon(
                      onPressed: onPick,
                      icon: const Icon(Icons.upload_file_rounded),
                      label: const Text('Upload'),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton.icon(
                      onPressed: onPreview,
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: const Text('Test'),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BellSectionCard extends StatelessWidget {
  const _BellSectionCard({
    required this.title,
    required this.subtitle,
    required this.items,
    required this.onAdd,
    required this.onRemove,
  });

  final String title;
  final String subtitle;
  final List<Duration> items;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemove;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 12),
            if (items.isEmpty)
              const Text('No bell times yet')
            else
              ...List<Widget>.generate(items.length, (int index) {
                final Duration item = items[index];
                return ListTile(
                  dense: true,
                  contentPadding: EdgeInsets.zero,
                  title: Text(_formatDuration(item)),
                  trailing: IconButton(
                    onPressed: () => onRemove(index),
                    icon: const Icon(Icons.delete_outline),
                  ),
                );
              }),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.add),
              label: const Text('Add Time'),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDuration(Duration value) {
    final int totalSeconds = value.inSeconds;
    final int hours = totalSeconds ~/ 3600;
    final int minutes = (totalSeconds % 3600) ~/ 60;
    final int seconds = totalSeconds % 60;
    return '${_pad(hours)}:${_pad(minutes)}:${_pad(seconds)}';
  }

  String _pad(int value) => value.toString().padLeft(2, '0');
}

enum SessionState { preparing, active, finished }

class ActiveSessionPage extends StatefulWidget {
  const ActiveSessionPage({super.key, required this.session});
  final CustomSessionConfig session;

  @override
  State<ActiveSessionPage> createState() => _ActiveSessionPageState();
}

class _ActiveSessionPageState extends State<ActiveSessionPage> {
  late SessionState _state;
  late int _remainingPrepSeconds;
  late int _remainingSessionSeconds;
  Timer? _timer;

  final AudioPlayer _startSoundPlayer = AudioPlayer();
  final AudioPlayer _bgmPlayer = AudioPlayer();
  final AudioPlayer _endSoundPlayer = AudioPlayer();
  final AudioPlayer _regularBellPlayer = AudioPlayer();
  final AudioPlayer _irregularBellPlayer = AudioPlayer();

  final List<int> _regularBellSeconds = [];
  final List<int> _irregularBellSeconds = [];
  final Set<int> _playedRegularBells = {};
  final Set<int> _playedIrregularBells = {};

  bool _isReady = false;

  @override
  void initState() {
    super.initState();
    WakelockPlus.enable();
    _state = SessionState.preparing;
    _remainingPrepSeconds = widget.session.preparationSeconds;
    _remainingSessionSeconds = widget.session.duration.inSeconds;

    _initSession();
  }

  Future<void> _initSession() async {
    await _setupAudio();
    _scheduleBells();
    if (mounted) {
      setState(() {
        _isReady = true;
      });
      _startTimer();
    }
  }

  Future<void> _setupAudio() async {
    Future<void> trySetPath(
      AudioPlayer player,
      String? path, {
      bool loop = false,
    }) async {
      if (path == null) return;
      try {
        if (path.startsWith('asset:')) {
          await player.setAsset(path.substring(6));
        } else {
          await player.setFilePath(path);
        }
        if (loop) await player.setLoopMode(LoopMode.one);
      } catch (e) {
        debugPrint('Error setting path $path: $e');
      }
    }

    await Future.wait([
      trySetPath(_startSoundPlayer, widget.session.startSoundFilePath),
      trySetPath(
        _bgmPlayer,
        widget.session.backgroundMusicFilePath,
        loop: true,
      ),
      trySetPath(_endSoundPlayer, widget.session.endSoundFilePath),
      trySetPath(_regularBellPlayer, widget.session.regularBellSoundFilePath),
      trySetPath(
        _irregularBellPlayer,
        widget.session.irregularBellSoundFilePath,
      ),
    ]);

    await Future.wait([
      _startSoundPlayer.setVolume(widget.session.bellVolume),
      _regularBellPlayer.setVolume(widget.session.bellVolume),
      _irregularBellPlayer.setVolume(widget.session.bellVolume),
      _bgmPlayer.setVolume(widget.session.backgroundVolume),
      _endSoundPlayer.setVolume(widget.session.endVolume),
    ]);
  }

  void _scheduleBells() {
    int totalDuration = widget.session.duration.inSeconds;

    for (final duration in widget.session.regularBells) {
      int interval = duration.inSeconds;
      if (interval <= 0) continue;

      for (int time = interval; time < totalDuration; time += interval) {
        _regularBellSeconds.add(time);
      }
    }

    final random = Random();

    for (final duration in widget.session.irregularBells) {
      int window = duration.inSeconds;
      if (window <= 0) continue;

      for (int start = 0; start < totalDuration; start += window) {
        int end = start + window;
        if (end > totalDuration) end = totalDuration;
        int chunkDuration = end - start;
        if (chunkDuration > 0) {
          _irregularBellSeconds.add(start + random.nextInt(chunkDuration));
        }
      }
    }
  }

  void _startTimer() {
    if (_remainingPrepSeconds <= 0) {
      _startSession();
    }
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {
        if (_state == SessionState.preparing) {
          if (_remainingPrepSeconds > 0) {
            _remainingPrepSeconds--;
          }
          if (_remainingPrepSeconds <= 0) {
            _startSession();
          }
        } else if (_state == SessionState.active) {
          if (_remainingSessionSeconds > 0) {
            _remainingSessionSeconds--;
            _checkBells();
          }
          if (_remainingSessionSeconds <= 0) {
            _finishSession();
          }
        }
      });
    });
  }

  void _startSession() {
    _state = SessionState.active;
    if (widget.session.startSoundFilePath != null) {
      _startSoundPlayer.seek(Duration.zero);
      _startSoundPlayer.play();
    }

    if (widget.session.backgroundMusicFilePath != null) {
      _bgmPlayer.seek(Duration.zero);
      _bgmPlayer.play();
    }
  }

  void _checkBells() {
    int elapsed = widget.session.duration.inSeconds - _remainingSessionSeconds;
    bool shouldPlayRegular = _regularBellSeconds.contains(elapsed);
    bool shouldPlayIrregular = _irregularBellSeconds.contains(elapsed);

    if (shouldPlayRegular && !_playedRegularBells.contains(elapsed)) {
      _playBell(_regularBellPlayer);
      _playedRegularBells.add(elapsed);
    }
    if (shouldPlayIrregular && !_playedIrregularBells.contains(elapsed)) {
      _playBell(_irregularBellPlayer);
      _playedIrregularBells.add(elapsed);
    }
  }

  Future<void> _playBell(AudioPlayer player) async {
    try {
      await player.stop();
      await player.seek(Duration.zero);
      await player.play();
    } catch (e) {
      // ignore
    }
  }

  void _finishSession() {
    _timer?.cancel();
    _state = SessionState.finished;
    _bgmPlayer.stop();

    if (widget.session.endSoundFilePath != null) {
      _endSoundPlayer.seek(Duration.zero);
      _endSoundPlayer.play();
    }
  }

  @override
  void dispose() {
    WakelockPlus.disable();
    _timer?.cancel();
    _startSoundPlayer.dispose();
    _bgmPlayer.dispose();
    _endSoundPlayer.dispose();
    _regularBellPlayer.dispose();
    _irregularBellPlayer.dispose();
    super.dispose();
  }

  String _formatTime(int totalSeconds) {
    final int hours = totalSeconds ~/ 3600;
    final int minutes = (totalSeconds % 3600) ~/ 60;
    final int seconds = totalSeconds % 60;
    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    if (!_isReady) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.session.name)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    String titleText = '';
    String timeText = '';

    switch (_state) {
      case SessionState.preparing:
        titleText = 'Preparation';
        timeText = _formatTime(_remainingPrepSeconds);
        break;
      case SessionState.active:
        titleText = 'Meditating';
        timeText = _formatTime(_remainingSessionSeconds);
        break;
      case SessionState.finished:
        titleText = 'Finished';
        timeText = '00:00';
        break;
    }

    return Scaffold(
      appBar: AppBar(title: Text(widget.session.name)),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(titleText, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 20),
            Text(
              timeText,
              style: Theme.of(context).textTheme.displayLarge?.copyWith(
                fontWeight: FontWeight.w300,
                fontSize: 80,
              ),
            ),
            const SizedBox(height: 40),
            if (_state != SessionState.finished)
              FilledButton.icon(
                onPressed: () {
                  _finishSession();
                  setState(() {});
                },
                icon: const Icon(Icons.stop),
                label: const Text('End Session'),
              ),
          ],
        ),
      ),
    );
  }
}
