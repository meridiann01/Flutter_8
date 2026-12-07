// имена маршрутов приложения — все переходы выполняются по этим
// константам, пути собраны в одном месте (в методичке маршруты
// хранят как строки вида '/login')
class Routes {
  static const loading = '/'; // экран заставки (стартовый маршрут)
  static const login = '/login'; // экран авторизации
  static const register = '/register'; // экран регистрации
  static const home = '/home'; // основной экран
  static const detail = '/detail'; // экран детализации пункта
}
