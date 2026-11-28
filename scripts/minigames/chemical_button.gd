class_name ChemicalButton
extends Button
## Tombol satu cairan kimia. Duplikat node ini di minigame_alchemy.tscn > Chemicals untuk
## menambah cairan. Warna tombol diatur di Inspector (Theme Overrides > Styles).

## ID unik, dipakai untuk mencocokkan resep.
@export var chemical_id: String = "B"
## Nama pendek yang tampil di lencana resep.
@export var chemical_name: String = "BIRU"
