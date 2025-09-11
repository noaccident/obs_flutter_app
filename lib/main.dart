import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hw_obs/model/response/list_object_response.dart';
import 'package:flutter_hw_obs/obs_client.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

// Import the main client file from our SDK

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'OBS Flutter Demo',
      // --- 亮色主题 ---
      theme: ThemeData(
        // primarySwatch: Colors.blue, // <-- 删除这一行
        useMaterial3: true,
        brightness: Brightness.light,
        colorSchemeSeed: Colors.blue,
      ),
      // --- 暗色主题 (你的暗色主题写法是正确的) ---
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
      ),
      themeMode: ThemeMode.system,
      home: const ObsDemoPage(),
    );
  }
}

class ObsDemoPage extends StatefulWidget {
  const ObsDemoPage({super.key});

  @override
  State<ObsDemoPage> createState() => _ObsDemoPageState();
}

class _ObsDemoPageState extends State<ObsDemoPage> {
  // --- 1. 配置你的 OBS 信息 ---
  // !! 警告: 在生产环境中，不要将AK/SK硬编码在代码中。
  // !! 应该通过安全的方式（例如后端服务器下发临时密钥）获取。
  final String _bucketName = 'public-read'; // <-- REPLACE
  final ObsConfiguration _config = ObsConfiguration(
    endpoint: 'obs.cn-north-4.myhuaweicloud.com', // <-- REPLACE with your endpoint
    accessKey: 'HST3WRR8AX7ULHLEC9XO', // <-- REPLACE
    secretKey: 'GwZ6Dm2JHK8svA8xBkySpkduM2Rbfb28VgQWLQjF', // <-- REPLACE
    securityToken: "ggpjbi1ub3J0aC00T3Z7ImFjY2VzcyI6IkhTVDNXUlI4QVg3VUxITEVDOVhPIiwiaXNzdWVkX2F0IjoxNzU3NTM1MDY1ODU2LCJtZXRob2RzIjpbInRva2VuIl0sInJvbGUiOltdLCJyb2xldGFnZXMiOltdLCJ0aW1lb3V0X2F0IjoxNzU3NTM4NjY1ODU2LCJ1c2VyIjp7ImRvbWFpbiI6eyJpZCI6IjA5ZTRkYjE0NTcwMDI2ZGMwZjM3YzAxZDIxYjc0NjYwIiwibmFtZSI6Im5vYWNjaWRlbnQifSwiaWQiOiIwOWU0ZGIxNTJlMDBmNTlhMWY1YWMwMWQ2MGI0NDY3MSIsIm5hbWUiOiJub2FjY2lkZW50IiwicGFzc3dvcmRfZXhwaXJlc19hdCI6IiIsInVzZXJfdHlwZSI6MTd9fY7CQNw7RdRQ4K8OZ84ay1zbcj8r1OlF53Zw8Pny7l2ZsiccqFtYSr9bJICJ841HjoVOkHDnjqtcfruHYT5XbRapc6XOhnTZLo4rmQn5PceMKqcTEYWXbH_WfYi-YnpdwAY44Ypq0KVo8J2UZmbP39JXGOZJXqqKN7o_5peM2Ufd9lBBuS13R1FqgqB_BwoBFWOgrHiUTo9sFXn4y-oiEP6uyDPn8Z-4eGq3r3pUBN_yN_E9nvyJDjiFvQ9fWdf3ToYkTbXB6pcA6kTV5nVKn-LuQUZDAfdY7BybADJP0aTa83w84EXWAgBHEfzY3Dtu6eWAhdtd1JeqKXbLkII7H8c=", // <-- Optional, only if using temporary credentials
  );

  late final ObsClient _obsClient;
  bool _isLoading = false;
  String _status = '正在初始化...';
  List<ObsObject> _objects = [];
  
  @override
  void initState() {
    super.initState();
    _obsClient = ObsClient(configuration: _config);
    ObsLogger.level = LogLevel.basic; // Enable basic logging for debugging
    _refreshList();
  }

  @override
  void dispose() {
    _obsClient.close();
    super.dispose();
  }

 // 更新状态并在界面上显示
  void _updateStatus(String message, {bool isError = false}) {
    print(message); // 在控制台也打印一份日志
    setState(() {
      _status = message;
    });
    // 如果有错误，显示一个 SnackBar 提示
    if (isError && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.redAccent),
      );
    }
  }

  // 统一的加载状态管理和异常处理
  Future<void> _runObsOperation(Future<void> Function() operation) async {
    if (_config.accessKey == 'YOUR_AK' || _bucketName == 'YOUR_BUCKET_NAME') {
      _updateStatus('请在 main.dart 文件中配置你的 AK/SK、Endpoint 和桶名称！', isError: true);
      return;
    }
    if (_isLoading) return;
    setState(() {
      _isLoading = true;
      _status = '操作执行中...';
    });
    try {
      await operation();
    } on ObsException catch (e) {
      _updateStatus(
        'OBS 操作失败: ${e.errorMessage} (Code: ${e.errorCode}, StatusCode: ${e.statusCode})',
        isError: true,
      );
    } catch (e) {
      _updateStatus('发生未知错误: $e', isError: true);
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _refreshList() async {
    await _runObsOperation(() async {
      _updateStatus('Listing objects...');
      final result = await _obsClient.listObjects(_bucketName);
      if (mounted) {
        setState(() {
          _objects = result.objects;
          _objects.sort((a, b) => b.lastModified.compareTo(a.lastModified));
        });
      }
      _updateStatus('List refreshed.');
    });
  }

    // 上传一个文本对象
  Future<void> _uploadObject() async {
    await _runObsOperation(() async {
      final objectKey = 'flutter-test-${DateTime.now().millisecondsSinceEpoch}.txt';
      final content = 'Hello from Flutter! Timestamp: ${DateTime.now()}';
      final data = Uint8List.fromList(utf8.encode(content));
      _updateStatus('正在上传对象: $objectKey');
      await _obsClient.putObject(_bucketName, objectKey, data);
      _updateStatus('上传成功: $objectKey');
      await _refreshList(); // 上传后自动刷新列表
    });
  }

  Future<void> _downloadObject() async {
    if (_objects.isEmpty) {
      _updateStatus('Bucket is empty.');
      return;
    }
    final latestObject = _objects.first;
    await _runObsOperation(() async {
      _updateStatus('Downloading: ${latestObject.key}');
      final obsObject = await _obsClient.getObject(_bucketName, latestObject.key);
      final tempDir = await getTemporaryDirectory();
      final savePath = '${tempDir.path}/${p.basename(latestObject.key)}';
      final file = File(savePath);
      
      final sink = file.openWrite();
      await obsObject.body.pipe(sink); // Stream data directly to the file
      
      _updateStatus('Download complete: $savePath');
    });
  }

  // 获取第一个对象的元数据
  Future<void> _getMetadata() async {
    if (_objects.isEmpty) {
      _updateStatus('桶内没有对象可供获取元数据', isError: true);
      return;
    }
    final objectKey = _objects.first.key;
    await _runObsOperation(() async {
      _updateStatus('正在获取元数据: $objectKey');
      final metadata = await _obsClient.getObjectMetadata(
        _bucketName,
        objectKey,
      );
      final metadataString =
          'ETag: ${metadata.etag}\n'
          'Content-Type: ${metadata.contentType}\n'
          'Size: ${metadata.contentLength} bytes\n'
          'Last-Modified: ${metadata.lastModified?.toLocal()}';
      _updateStatus('获取元数据成功:\n$metadataString');
    });
  }

    // 复制第一个对象
  Future<void> _copyObject() async {
    if (_objects.isEmpty) {
      _updateStatus('桶内没有对象可供复制', isError: true);
      return;
    }
    final sourceKey = _objects.first.key;
    final destinationKey = 'copy-of-$sourceKey';
    await _runObsOperation(() async {
      _updateStatus('正在复制对象: $sourceKey -> $destinationKey');
      await _obsClient.copyObject(_bucketName,sourceKey, _bucketName,destinationKey,
      );
      _updateStatus('复制成功!');
      await _refreshList(); // 复制后刷新列表
    });
  }

  // 删除第一个对象
  Future<void> _deleteObject() async {
    if (_objects.isEmpty) {
      _updateStatus('桶内没有对象可供删除', isError: true);
      return;
    }
    final objectKey = _objects.first.key;
    await _runObsOperation(() async {
      _updateStatus('正在删除对象: $objectKey');
      await _obsClient.deleteObject(_bucketName, objectKey);
      _updateStatus('删除成功: $objectKey');
      await _refreshList(); // 删除后自动刷新列表
    });
  }

  Future<void> _uploadFile() async {
    final result = await FilePicker.platform.pickFiles();
    if (result!= null) {
      final file = File(result.files.single.path!);
      final objectKey = 'flutter-upload/${p.basename(file.path)}';
      
      await _runObsOperation(() async {
        _updateStatus('Uploading: $objectKey');
        await _obsClient.putObject(_bucketName, objectKey, file);
        _updateStatus('Upload successful!');
        await _refreshList();
      });
    }
  }

// 为第一个对象创建授权下载URL
  Future<void> _createSignedUrl() async {
    if (_objects.isEmpty) {
      _updateStatus('桶内没有对象可供创建URL', isError: true);
      return;
    }
    final objectKey = _objects.first.key;
    await _runObsOperation(() async {
      _updateStatus('正在生成授权URL: $objectKey');
      final signedUrlRequest = SignedUrlRequest(
        method: SignedUrlMethod.GET,
        bucketName: _bucketName, 
        objectKey: objectKey
      );
      final url = _obsClient.createSignedUrl(signedUrlRequest);
      _updateStatus('授权URL已生成并复制到剪贴板 (有效期1小时)');
      // 将URL复制到剪贴板，方便测试
      await Clipboard.setData(ClipboardData(text: url));
      print('Signed URL: $url');
    });
  }

  // --- 4. 构建界面 ---
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('OBS Flutter Demo'),
        actions: [
          // 添加 一个刷新按钮
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _isLoading ? null : _refreshList,
          ),
        ],
      ),
      body: Column(
        children: <Widget>[
          // 操作按钮区域
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
            child: Wrap(
              spacing: 8.0, // 按钮之间的水平间距
              runSpacing: 4.0, // 按钮之间的垂直间距
              alignment: WrapAlignment.center,
              children: <Widget>[
                ElevatedButton(
                  onPressed: _isLoading ? null : _uploadObject,
                  child: const Text('上传对象'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.error,
                  ),
                  onPressed: _isLoading ? null : _uploadFile,
                  child: Text(
                    '上传文件',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onError,
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: _isLoading ? null : _downloadObject,
                  child: const Text('下载对象'),
                ),
                ElevatedButton(
                  onPressed: _isLoading ? null : _getMetadata,
                  child: const Text('获取元数据'),
                ),
                ElevatedButton(
                  onPressed: _isLoading ? null : _copyObject,
                  child: const Text('复制对象'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.error,
                  ),
                  onPressed: _isLoading ? null : _deleteObject,
                  child: Text(
                    '删除对象',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onError,
                    ),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.black,
                  ),
                  onPressed: _isLoading ? null : _createSignedUrl,
                  child: const Text('生成授权URL'),
                ),
              ],
            ),
          ),
          // 状态显示文本
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 8.0,
            ),
            child: Text(_status, textAlign: TextAlign.center),
          ),
          // 加载指示器
          if (_isLoading) const LinearProgressIndicator(),
          const Divider(),
          // 对象列表
          Expanded(
            child: RefreshIndicator(
              onRefresh: _refreshList,
              child: _objects.isEmpty && !_isLoading
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Text(
                          _status.contains('失败') || _status.contains('错误')
                              ? '获取列表失败，请检查配置或网络后下拉刷新'
                              : '桶内是空的，点击上方按钮上传对象，或下拉刷新列表',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  : ListView.builder(
                      itemCount: _objects.length,
                      itemBuilder: (context, index) {
                        final obj = _objects[index];
                        return ListTile(
                          leading: const Icon(Icons.insert_drive_file_outlined),
                          title: Text(obj.key),
                          subtitle: Text(
                            '大小: ${(obj.size / 1024).toStringAsFixed(2)} KB  |  修改时间: ${obj.lastModified.toLocal()}',
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
