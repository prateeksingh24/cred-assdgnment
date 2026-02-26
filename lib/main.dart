import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'data/datasources/cards_remote_datasource.dart';
import 'data/repositories/cards_repository_impl.dart';
import 'domain/usecases/fetch_cards_usecase.dart';
import 'presentation/bloc/cards/cards_bloc.dart';
import 'presentation/bloc/carousel/carousel_bloc.dart';
import 'presentation/screens/home_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Dependency injection
    final httpClient = http.Client();
    final remoteDataSource = CardsRemoteDataSourceImpl(client: httpClient);
    final repository = CardsRepositoryImpl(remoteDataSource: remoteDataSource);
    final fetchCardsUseCase = FetchCardsUseCase(repository: repository);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'CRED Assignment',
      theme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.grey,
        scaffoldBackgroundColor: const Color(0xFF0F0F0F),
      ),
      home: MultiBlocProvider(
        providers: [
          BlocProvider(
            create: (_) => CardsBloc(fetchCardsUseCase: fetchCardsUseCase),
          ),
          BlocProvider(
            create: (_) => CarouselBloc(),
          ),
        ],
        child: const HomeScreen(),
      ),
    );
  }
}
