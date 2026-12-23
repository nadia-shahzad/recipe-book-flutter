COVER IMAGES BUNDLED WITH THE APP
=================================
Put the cover photo of each built-in recipe in THIS folder, using exactly these
file names (.jpg, .jpeg, .png or .webp all work):

  aloo_paratha.jpg
  chana_chaat.jpg
  chicken_biryani.jpg
  chicken_karahi.jpg
  chicken_sandwich.jpg
  creamy_pasta.jpg
  daal_chawal.jpg
  kheer.jpg
  omelette.jpg
  vegetable_pulao.jpg
  banana_pancakes.jpg

Because these files are part of the project (and of the zip you send), they are
packed into the app and show on every device that runs it, with or without internet.
The app never loads photos from the internet. If a file is missing, it shows a drawing.

Tips: keep each photo under about 500 KB (landscape, ~1000 px wide is plenty).
After adding or changing files, stop the app and run "flutter run" again.
Photos you pick from the gallery while using the app are stored on that phone only;
to ship such a recipe with the app, add it to lib/data/sample_recipes.dart and put
its photo here.

To CHANGE a photo: put the new file here with the same name and delete the old file of
that name (if two files have the same name with different extensions, .jpg is used first).
