import '../../../core/i18n/tr.dart';

abstract final class WishlistText {
  static const title = Tr('Saqlanganlar', 'Избранное', 'Wishlist');
  static const save = Tr('Saqlash: {name}', 'Сохранить: {name}', 'Save {name}');
  static const remove = Tr(
    'Saqlanganlardan olib tashlash: {name}',
    'Убрать из избранного: {name}',
    'Remove {name} from wishlist',
  );
  static const signInToSave = Tr(
    'Mahsulotni saqlash uchun hisobingizga kiring.',
    'Войдите, чтобы сохранить товар.',
    'Sign in to save this product.',
  );
  static const emptyTitle = Tr(
    'Hali hech narsa saqlanmagan',
    'Пока ничего не сохранено',
    'Nothing saved yet',
  );
  static const emptyBody = Tr(
    'Mahsulotni saqlash uchun yurakchani bosing.',
    'Нажмите на сердечко, чтобы сохранить товар.',
    'Tap the heart to save a product.',
  );
  static const browse = Tr(
    'Katalogga o‘tish',
    'Перейти в каталог',
    'Browse the catalog',
  );
  static const loadMore = Tr('Yana ko‘rsatish', 'Показать ещё', 'Show more');
}
