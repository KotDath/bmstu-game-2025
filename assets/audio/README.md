# Звуки для игры

## Структура папок

```
assets/audio/
├── weapons/
│   ├── shot_01.ogg
│   ├── shot_02.ogg
│   ├── melee_attack_01.ogg
│   └── melee_attack_02.ogg
├── enemies/
│   ├── enemy_attack_01.ogg
│   ├── enemy_attack_02.ogg
│   ├── enemy_death_01.ogg
│   └── enemy_death_02.ogg
├── pickup/
│   ├── pickup_weapon_01.ogg
│   ├── pickup_weapon_02.ogg
│   ├── pickup_item_01.ogg
│   └── pickup_item_02.ogg
└── player/
	├── player_death.ogg
	├── player_damage_01.ogg
	└── player_damage_02.ogg
```

## Как добавить звуки

1. **Поместите звуковые файлы** в соответствующие папки (создайте их при необходимости)
2. **Откройте сцену AudioManager** (`common/audio/audio_manager.tscn`)
3. **Выберите узел AudioManager** в инспекторе
4. **Добавьте звуки в соответствующие массивы**:
   - `Shot Sounds` - звуки выстрелов
   - `Melee Attack Sounds` - звуки атак ближнего боя
   - `Enemy Attack Sounds` - звуки атак врагов
   - `Enemy Death Sounds` - звуки смерти врагов
   - `Pickup Weapon Sounds` - звуки подбора оружия
   - `Pickup Item Sounds` - звуки подбора предметов
   - `Player Death Sounds` - звуки смерти игрока
   - `Player Damage Sounds` - звуки получения урона игроком

## Поддерживаемые форматы

- `.ogg` (Ogg Vorbis) - рекомендуемый
- `.wav` (WAV) - для коротких звуков
- `.mp3` (MP3) - поддерживается, но не рекомендуется

## Рекомендации

- **Короткие звуки** (выстрелы, попадания) - используйте WAV
- **Длинные звуки** (музыка, атмосфера) - используйте OGG
- **Громкость** - нормализуйте все звуки под одну громкость
- **Частота дискретизации** - 44.1 kHz для лучшего качества
- **Моно/Стерео** - моно для звуковых эффектов, стерео для музыки

## Интеграция в код

Звуки автоматически воспроизводятся в следующих ситуациях:

- **Выстрелы** - `AudioManager.play_shot_sound(position)`
- **Атака ближнего боя** - `AudioManager.play_melee_attack_sound(position)`
- **Атака врага** - `AudioManager.play_enemy_attack_sound(position)`
- **Смерть врага** - `AudioManager.play_enemy_death_sound(position)`
- **Подбор оружия** - `AudioManager.play_pickup_weapon_sound(position)`
- **Подбор предмета** - `AudioManager.play_pickup_item_sound(position)`
- **Смерть игрока** - `AudioManager.play_player_death_sound()`
- **Урон игроку** - `AudioManager.play_player_damage_sound()`

Если в массиве несколько звуков, будет выбран случайный. 
