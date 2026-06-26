import '../models/shoe.dart';
import '../state/app_store.dart';

List<Shoe> get favourites => AppStore.instance.favourites;

bool isFavourite(Shoe shoe) {
  return AppStore.instance.isFavourite(shoe);
}

void toggleFavourite(Shoe shoe) {
  AppStore.instance.toggleFavourite(shoe);
}
