import '../models/category.dart';
import '../models/word.dart';

final List<Category> categories = [
  Category(
    name: 'Fiesta',
    icon: '🎉',
    words: [
      Word(text: 'Globos', hint: 'Se inflan'),
      Word(text: 'Pastel', hint: 'Se sopla'),
      Word(text: 'Piñata', hint: 'Se rompe'),
      Word(text: 'Confeti', hint: 'Cae del cielo'),
      Word(text: 'Música', hint: 'Se baila'),
      Word(text: 'Baile', hint: 'Con música'),
      Word(text: 'Regalos', hint: 'Se envuelven'),
      Word(text: 'Velas', hint: 'Se apagan'),
      Word(text: 'DJ', hint: 'Pone la música'),
      Word(text: 'Karaoke', hint: 'Se canta'),
      // Agrega 90+ más
    ],
  ),
  Category(
    name: 'Deportes',
    icon: '⚽',
    words: [
      Word(text: 'Gol', hint: 'En fútbol'),
      Word(text: 'Canasta', hint: 'En básquet'),
      Word(text: 'Home Run', hint: 'En béisbol'),
      Word(text: 'Touchdown', hint: 'En fútbol americano'),
      Word(text: 'Ace', hint: 'En tenis'),
      Word(text: 'Checkmate', hint: 'En ajedrez'),
      Word(text: 'Podium', hint: 'Donde se para el ganador'),
      Word(text: 'Trofeo', hint: 'Se levanta'),
      Word(text: 'Arbitro', hint: 'Pita faltas'),
      Word(text: 'Entrenador', hint: 'Da instrucciones'),
      // Agrega 90+ más
    ],
  ),
  Category(
    name: 'Películas',
    icon: '🎬',
    words: [
      Word(text: 'Oscar', hint: 'Estatuilla dorada'),
      Word(text: 'Director', hint: 'Dice acción'),
      Word(text: 'Guion', hint: 'Lo escriben'),
      Word(text: 'Actor', hint: 'Interpreta'),
      Word(text: 'Efectos especiales', hint: 'Explosiones'),
      Word(text: 'Tráiler', hint: 'Avance'),
      Word(text: 'Taquilla', hint: 'Recaudación'),
      Word(text: 'Secuela', hint: 'Segunda parte'),
      Word(text: 'Remake', hint: 'Nueva versión'),
      Word(text: 'Cameo', hint: 'Aparición breve'),
      // Agrega 90+ más
    ],
  ),
  Category(
    name: 'Comida',
    icon: '🍕',
    words: [
      Word(text: 'Pizza', hint: 'Con queso'),
      Word(text: 'Hamburguesa', hint: 'Con pan'),
      Word(text: 'Sushi', hint: 'Con arroz'),
      Word(text: 'Taco', hint: 'Con tortilla'),
      Word(text: 'Pasta', hint: 'Italiana'),
      Word(text: 'Ensalada', hint: 'Con verduras'),
      Word(text: 'Postre', hint: 'Dulce'),
      Word(text: 'Sopa', hint: 'Caliente'),
      Word(text: 'Sandwich', hint: 'Con relleno'),
      Word(text: 'Batido', hint: 'Se bebe'),
      // Agrega 90+ más
    ],
  ),
  Category(
    name: 'Videojuegos',
    icon: '🎮',
    words: [
      Word(text: 'Nivel', hint: 'Se supera'),
      Word(text: 'Jefe final', hint: 'El más difícil'),
      Word(text: 'Power-up', hint: 'Da ventaja'),
      Word(text: 'Logro', hint: 'Se desbloquea'),
      Word(text: 'Multiplayer', hint: 'Con amigos'),
      Word(text: 'Online', hint: 'Por internet'),
      Word(text: 'Consola', hint: 'Donde se juega'),
      Word(text: 'Control', hint: 'Se presionan botones'),
      Word(text: 'DLC', hint: 'Contenido extra'),
      Word(text: 'Save', hint: 'Guardar partida'),
      // Agrega 90+ más
    ],
  ),
];
