# Contributing


https://github.com/user-attachments/assets/05677bc5-b531-43c3-8c88-17e5ceede23c


## Como rodar

### Credenciais de teste

O app consome a API pública [DummyJSON](https://dummyjson.com). Use as credenciais abaixo para login:

| Role | Usuário | Senha |
|---|---|---|
| `admin` | `emilys` | `emilyspass` |
| `moderator` | `oliviaw` | `oliviawpass` |

> A role `admin` tem acesso completo ao app, incluindo a aba de Usuários. A role `moderator` restringe o acesso à aba de Usuários.

### Pré-requisitos

| Requisito | Versão mínima | Como verificar |
|---|---|---|
| Flutter SDK | `^3.9.2` | `flutter --version` |
| Dart SDK | `^3.9.2` | `dart --version` |
| Android SDK | API 21+ | `flutter doctor` |
| Xcode (macOS, para iOS) | 15+ | `xcode-select --version` |
| CocoaPods (macOS, para iOS) | 1.15+ | `pod --version` |

Execute `flutter doctor` para validar que seu ambiente está configurado corretamente antes de prosseguir.

### Passo a passo

```bash
# 1. Clone o repositório
git clone https://github.com/SENAI-SD/prova-flutter-senior-00696-2026-101.568.999-06.git
cd prova-flutter-senior-00696-2026-101.568.999-06/task_radar

# 2. Instale as dependências
flutter pub get

# 3. Gere os arquivos de serialização (json_serializable)
dart run build_runner build --delete-conflicting-outputs

# 4. Rode o app
flutter run
```

### Rodando por plataforma

```bash
# Android (emulador ou dispositivo conectado)
flutter run -d android

# iOS (apenas macOS — requer Xcode)
cd ios && pod install && cd ..
flutter run -d ios

# Chrome (web)
flutter run -d chrome
```

### Testes

```bash
# Rodar todos os testes
flutter test

# Rodar com cobertura
flutter test --coverage

# Rodar apenas testes de uma feature específica
flutter test test/features/auth/
```

---

## Arquitetura

O projeto utiliza **Clean Architecture**, baseada nos princípios do Uncle Bob, adaptada para Flutter. A aplicação é dividida em três camadas principais — **Data**, **Domain** e **Presentation** — organizadas por feature, garantindo manutenção, escalabilidade e testabilidade.

A escolha se justifica por:

- **Separação de responsabilidades**: cada camada tem um papel claro. A camada de dados lida com APIs e cache, a de domínio contém regras de negócio puras, e a de apresentação gerencia UI e estado.
- **Testabilidade**: todas as classes dependem de abstrações (interfaces). Isso permite substituir qualquer dependência por mocks nos testes, sem precisar de infraestrutura real.
- **Independência de frameworks**: a camada de domínio é Dart puro, sem dependência de Flutter, Dio ou Hive. Se amanhã a lib de HTTP ou o banco local mudar, apenas a camada de dados é afetada.
- **Escalabilidade**: novas features são adicionadas criando um novo diretório em `features/`, sem impactar as existentes.

### Fluxo de dados

```
UI (Page) → BLoC → UseCase → Repository (abstração)
                                    ↓
                           Repository (implementação)
                           ├── RemoteDataSource (API)
                           └── LocalDataSource (Cache)
```

O `Repository` decide se busca dados da API ou do cache local com base na conectividade (offline-first).

### Stack técnica

| Aspecto | Tecnologia |
|---|---|
| Gerenciamento de estado | BLoC (`flutter_bloc`) |
| Injeção de dependência | `get_it` |
| Rotas | `go_router` com `ShellRoute` |
| HTTP client | `dio` com interceptors (auth + logging) |
| Serialização | `json_serializable` |
| Persistência local | `hive_flutter` |
| Armazenamento seguro | `flutter_secure_storage` |
| Error handling | `dartz` (`Either<Failure, T>`) |
| Testes | `mocktail` + `bloc_test` |

---

## Estrutura de pastas

```
lib/
├── main.dart                           → Ponto de entrada
├── app.dart                            → MaterialApp.router com ThemeBloc
├── bootstrap.dart                      → Inicialização (Hive, DI)
│
├── core/                               → Módulos transversais a todas as features
│   ├── constants/
│   │   ├── api_constants.dart          → Base URL e endpoints da API
│   │   ├── app_constants.dart          → Constantes gerais (paginação, timeouts)
│   │   ├── app_strings.dart            → Strings centralizadas do app
│   │   └── storage_constants.dart      → Nomes de boxes do Hive
│   ├── di/
│   │   └── injection_container.dart    → Registro de dependências (get_it)
│   ├── error/
│   │   ├── exceptions.dart             → Exceções da camada de dados
│   │   └── failures.dart               → Falhas da camada de domínio (sealed class)
│   ├── network/
│   │   ├── auth_interceptor.dart       → Interceptor JWT (attach token + refresh)
│   │   ├── dio_client.dart             → Fábrica do Dio configurado
│   │   ├── logging_interceptor.dart    → Log de requests/responses
│   │   └── network_info.dart           → Verificação de conectividade
│   ├── router/
│   │   ├── app_router.dart             → GoRouter com ShellRoute e auth guard
│   │   └── route_names.dart            → Constantes de nomes de rotas
│   ├── storage/
│   │   └── secure_storage.dart         → Abstração + impl para tokens
│   ├── theme/
│   │   ├── app_colors.dart             → Paleta de cores
│   │   └── app_theme.dart              → ThemeData light e dark
│   ├── typedefs/
│   │   └── typedefs.dart               → Aliases (ResultFuture, DataMap)
│   ├── usecase/
│   │   ├── usecase.dart                → Contrato base UseCase<Type, Params>
│   │   └── no_params.dart              → Classe NoParams para usecases sem entrada
│   └── widgets/
│       ├── app_error_widget.dart       → Widget de erro com retry
│       └── loading_widget.dart         → Indicador de loading
│
├── features/                           → Features isoladas com Clean Architecture
│   ├── auth/
│   │   ├── data/
│   │   │   ├── datasources/            → Remote (API) e Local (tokens)
│   │   │   ├── models/                 → Modelos com serialização JSON
│   │   │   └── repositories/           → Implementação do repositório
│   │   ├── domain/
│   │   │   ├── entities/               → Entidades puras (sem serialização)
│   │   │   ├── repositories/           → Contrato abstrato do repositório
│   │   │   └── usecases/              → Casos de uso (login, logout, refresh)
│   │   └── presentation/
│   │       ├── bloc/                   → AuthBloc, events e states
│   │       ├── pages/                  → LoginPage
│   │       └── widgets/                → Componentes específicos de auth
│   ├── dashboard/                      → Mesma estrutura (data/domain/presentation)
│   ├── profile/                        → Mesma estrutura
│   ├── todos/                          → Mesma estrutura
│   ├── users/                          → Mesma estrutura
│   └── settings/
│       └── presentation/               → Apenas apresentação (ThemeBloc, SettingsPage)
│
└── shared/
    └── presentation/
        └── pages/
            └── shell_page.dart         → Scaffold com BottomNavigationBar (ShellRoute)
```

### Organização das features

Cada feature agrupa suas próprias camadas (data, domain, presentation) dentro do seu diretório. Isso mantém o código coeso e facilita a navegação, code reviews e remoção de funcionalidades sem impacto colateral.

### core/ vs shared/

- **`core/`** contém infraestrutura técnica: rede, DI, rotas, erros, tema. Não tem UI (exceto widgets genéricos de loading/error).
- **`shared/`** contém componentes de UI que servem múltiplas features (como o `ShellPage` com a bottom navigation).

---

## Bônus: Feature Flags com Firebase Remote Config

O projeto inclui um sistema de **Feature Flags** integrado ao **Firebase Remote Config**, permitindo ativar/desativar funcionalidades remotamente sem precisar publicar uma nova versão do app.

### Arquivos de configuração versionados

Os arquivos de configuração do Firebase (`google-services.json`, `GoogleService-Info.plist` e `firebase_options.dart`) estão **versionados no repositório** intencionalmente. Isso significa que ao clonar o projeto, o Firebase já estará configurado e pronto para uso — **não é necessário criar um projeto Firebase próprio para testar**.

> **Nota:** Se o Firebase não estiver acessível (ex: projeto desativado), o app continua funcionando normalmente com os valores padrão das flags, graças ao tratamento de erros resiliente implementado no `bootstrap.dart`.

### Feature Flags disponíveis

| Flag | Tipo | Padrão | Efeito no app |
|---|---|---|---|
| `enable_new_todo_creation` | Boolean | `true` | Controla a visibilidade do FAB (botão de criar tarefa) |
| `show_users_tab` | Boolean | `true` | Controla a visibilidade da aba "Usuários" (combinada com role admin) |
| `maintenance_mode` | Boolean | `false` | Exibe uma tela de manutenção no lugar do app inteiro |
| `app_version_message` | String | `""` | Exibe um banner informativo no topo do Dashboard |

Manutenção: maintenance_mode (quando `true`, o app abre e navega para a tela de manutenção)
<img width="348" height="684" alt="simulator_screenshot_2897AC6F-0EEB-4495-BF04-4E89AADFAB29" src="https://github.com/user-attachments/assets/c619f24b-8545-41d6-8923-7d8c65d7b647" />

Desabilitar criação de tarefas: enable_new_todo_creation (quando `false` nao mostra o botão de adicionar tarefa)
<img width="348" height="684" alt="image" src="https://github.com/user-attachments/assets/160813d0-aae7-4da1-b059-2ac370e03a65" />

Mensagem: app_version_message (quando tiver valor no campo, vai mostrar no dashboard)
<img width="348" height="684" alt="image" src="https://github.com/user-attachments/assets/1b78b11f-323d-4577-a599-c1125347e368" />





### Como funciona

1. **Inicialização**: O Firebase é inicializado no `bootstrap.dart` com `try-catch` — se falhar, o app usa os valores padrão
2. **Cubit global**: O `FeatureFlagCubit` é fornecido na raiz do app (`app.dart`) via `MultiBlocProvider` e carrega as flags ao iniciar
3. **Consumo nas páginas**: As páginas acessam as flags via `BlocBuilder<FeatureFlagCubit, FeatureFlagState>`, com getters tipados no state (ex: `flagState.maintenanceMode`)
4. **Defaults seguros**: Mesmo antes das flags carregarem, os getters retornam valores padrão — a UI nunca quebra


## Fluxo GIT:

<img width="2000" height="499" alt="image" src="https://github.com/user-attachments/assets/84ab768c-7f52-4a25-b4d5-3961ad862df1" />

## Obrigado pelo seu tempo!
