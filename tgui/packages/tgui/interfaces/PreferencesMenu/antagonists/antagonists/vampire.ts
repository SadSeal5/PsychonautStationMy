import { type Antagonist, Category } from '../base';

const Vampire: Antagonist = {
  key: 'vampire',
  name: 'Vampire',
  description: [
    `
      Quench your thirst by draining the blood of living victims to evolve
      supernatural powers. Avoid starlight, and rest in a coffin to recover.
    `,
  ],
  category: Category.Roundstart,
};

export default Vampire;
