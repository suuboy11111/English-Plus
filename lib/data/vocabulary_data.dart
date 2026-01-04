import '../models/vocabulary.dart';

class VocabularyData {
  static List<Vocabulary> getSampleVocabularies() {
    return [
      Vocabulary(
        id: '1',
        word: 'Hello',
        meaning: 'Xin chào',
        pronunciation: '/həˈloʊ/',
        example: 'Hello, how are you?',
        exampleTranslation: 'Xin chào, bạn khỏe không?',
        category: 'Greetings',
        difficulty: 1,
      ),
      Vocabulary(
        id: '2',
        word: 'Beautiful',
        meaning: 'Đẹp, xinh đẹp',
        pronunciation: '/ˈbjuːtɪfəl/',
        example: 'She is a beautiful girl.',
        exampleTranslation: 'Cô ấy là một cô gái xinh đẹp.',
        category: 'Adjectives',
        difficulty: 2,
      ),
      Vocabulary(
        id: '3',
        word: 'Knowledge',
        meaning: 'Kiến thức',
        pronunciation: '/ˈnɑːlɪdʒ/',
        example: 'Knowledge is power.',
        exampleTranslation: 'Kiến thức là sức mạnh.',
        category: 'Education',
        difficulty: 3,
      ),
      Vocabulary(
        id: '4',
        word: 'Opportunity',
        meaning: 'Cơ hội',
        pronunciation: '/ˌɑːpərˈtuːnəti/',
        example: 'This is a great opportunity for you.',
        exampleTranslation: 'Đây là một cơ hội tuyệt vời cho bạn.',
        category: 'Business',
        difficulty: 3,
      ),
      Vocabulary(
        id: '5',
        word: 'Delicious',
        meaning: 'Ngon, ngon miệng',
        pronunciation: '/dɪˈlɪʃəs/',
        example: 'This food is delicious.',
        exampleTranslation: 'Món ăn này rất ngon.',
        category: 'Food',
        difficulty: 2,
      ),
      Vocabulary(
        id: '6',
        word: 'Adventure',
        meaning: 'Cuộc phiêu lưu',
        pronunciation: '/ədˈventʃər/',
        example: 'Life is an adventure.',
        exampleTranslation: 'Cuộc sống là một cuộc phiêu lưu.',
        category: 'Travel',
        difficulty: 3,
      ),
      Vocabulary(
        id: '7',
        word: 'Confidence',
        meaning: 'Sự tự tin',
        pronunciation: '/ˈkɑːnfɪdəns/',
        example: 'She speaks with confidence.',
        exampleTranslation: 'Cô ấy nói với sự tự tin.',
        category: 'Personality',
        difficulty: 4,
      ),
      Vocabulary(
        id: '8',
        word: 'Grateful',
        meaning: 'Biết ơn',
        pronunciation: '/ˈɡreɪtfəl/',
        example: 'I am grateful for your help.',
        exampleTranslation: 'Tôi biết ơn sự giúp đỡ của bạn.',
        category: 'Emotions',
        difficulty: 3,
      ),
      Vocabulary(
        id: '9',
        word: 'Achievement',
        meaning: 'Thành tựu',
        pronunciation: '/əˈtʃiːvmənt/',
        example: 'This is a great achievement.',
        exampleTranslation: 'Đây là một thành tựu lớn.',
        category: 'Success',
        difficulty: 4,
      ),
      Vocabulary(
        id: '10',
        word: 'Wonderful',
        meaning: 'Tuyệt vời',
        pronunciation: '/ˈwʌndərfəl/',
        example: 'Have a wonderful day!',
        exampleTranslation: 'Chúc bạn một ngày tuyệt vời!',
        category: 'Adjectives',
        difficulty: 2,
      ),
    ];
  }
}







