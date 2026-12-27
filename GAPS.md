# Gaps met in Aether and aether-ui

Any that is met goes in this file, and comes out of it when it is fixed. There is none in Aether
at 0.1039.0, and one in aether-ui at `eb17c47`, which is mended here: [the changes made to
each](vendor/README.md).

## A textarea cannot be lower than 80 on GTK

`set_height(area, 55)` leaves it 80 high, over what is under it: the scroll view around it is
made with a least height that nothing takes back. Mended here.
