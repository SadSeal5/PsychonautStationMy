import { type Antagonist, Category } from '../base';

const Vampire: Antagonist = {
  key: 'vampire',
  name: 'Vampire',
  description: [
    `
      Sate your thirst by draining blood from living victims to develop
      supernatural powers. Avoid starlight and holy things, and rest in a
      coffin to recover.
    `,
  ],
  category: Category.Roundstart,
};

export default Vampire;
