import 'dart:io';
import 'dart:convert';

void main() async {
  print('=== CHAT P2P (DOIS TERMINAIS) ===');
  print('Escolha sua função:');
  print('1 - Criar a sala (Servidor)');
  print('2 - Entrar na sala (Cliente)');
  stdout.write('Digite 1 ou 2: ');
  
  String? opcao = stdin.readLineSync();

  if (opcao == '1') {
    await iniciarServidor();
  } else if (opcao == '2') {
    await iniciarCliente();
  } else {
    print(' Opção inválida. Rode o programa novamente.');
  }
}

// FUNÇÃO DO TERMINAL 1 (SERVIDOR)
Future<void> iniciarServidor() async {
  var servidor = await ServerSocket.bind(InternetAddress.anyIPv4, 4040);
  print('\n Sala criada! Aguardando o outro terminal conectar...');

  await for (var socket in servidor) {
    print(' Alguém entrou na sala! Podem começar a conversar.\n');

    socket.listen((List<int> data) {
      print('Amigo: ${utf8.decode(data).trim()}');
    }, onDone: () {
      print('\n O amigo saiu do chat.');
      exit(0);
    });

    stdin.listen((List<int> data) {
      socket.add(data);
    });
  }
}

// FUNÇÃO DO TERMINAL 2 (CLIENTE)
Future<void> iniciarCliente() async {
  print('\n Conectando à sala...');
  try {
    var socket = await Socket.connect('127.0.0.1', 4040);
    print(' Conectado com sucesso! Podem começar a conversar.\n');

    socket.listen((List<int> data) {
      print('Amigo: ${utf8.decode(data).trim()}');
    }, onDone: () {
      print('\n O criador da sala encerrou o chat.');
      exit(0);
    });

    stdin.listen((List<int> data) {
      socket.add(data);
    });
  } catch (e) {
    print('\n Erro ao conectar. Tem certeza que o Terminal 1 já criou a sala?');
  }
}