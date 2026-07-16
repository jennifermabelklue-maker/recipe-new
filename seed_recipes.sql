-- ============================================================
-- Seed data: ~20 "official" recipes visible to every user.
-- Run this AFTER schema.sql, in the Supabase SQL Editor.
-- user_id is left NULL, which the RLS policy treats as public.
-- ============================================================

insert into public.recipes
(title, description, cuisine, category, prep_time_minutes, cook_time_minutes, servings, ingredients, instructions, tags, is_public)
values
('Spaghetti Carbonara', 'A creamy Roman classic made with eggs, cheese, and crispy pork, no cream needed.', 'Italian', 'dinner', 10, 15, 4,
 '["400g spaghetti", "150g pancetta or guanciale, diced", "3 large eggs", "1 cup grated Pecorino Romano", "1/2 cup grated Parmesan", "Freshly cracked black pepper", "Salt for pasta water"]'::jsonb,
 '["Bring a large pot of salted water to a boil and cook spaghetti until al dente.", "While pasta cooks, fry the pancetta in a large pan over medium heat until crisp.", "Whisk the eggs with the Pecorino and Parmesan in a bowl.", "Reserve 1 cup of pasta water, then drain the pasta.", "Off the heat, toss the hot pasta with the pancetta, then quickly stir in the egg mixture, adding pasta water a little at a time until glossy and creamy.", "Finish with plenty of black pepper and serve immediately."]'::jsonb,
 array['pasta','italian','quick'], true),

('Chicken Tikka Masala', 'Marinated grilled chicken simmered in a spiced, creamy tomato sauce.', 'Indian', 'dinner', 30, 40, 4,
 '["700g chicken thighs, cubed", "1 cup plain yogurt", "2 tbsp lemon juice", "2 tbsp garam masala", "1 tbsp ground cumin", "1 tbsp paprika", "4 cloves garlic, minced", "1 tbsp grated ginger", "2 tbsp butter", "1 onion, diced", "1 can (400g) crushed tomatoes", "1 cup heavy cream", "Fresh cilantro to garnish"]'::jsonb,
 '["Mix yogurt, lemon juice, half the garam masala, cumin, paprika, garlic and ginger; marinate chicken for at least 1 hour.", "Grill or pan-sear chicken until charred and cooked through; set aside.", "Melt butter in a pot, saute onion until soft.", "Add remaining garam masala and cook 1 minute until fragrant.", "Stir in crushed tomatoes and simmer 10 minutes.", "Add cream and cooked chicken, simmer 10 more minutes.", "Garnish with cilantro and serve with rice or naan."]'::jsonb,
 array['curry','spicy','indian'], true),

('Classic Guacamole', 'Simple, fresh avocado dip ready in minutes.', 'Mexican', 'snack', 10, 0, 4,
 '["3 ripe avocados", "1 lime, juiced", "1/2 red onion, finely diced", "1 tomato, diced", "1 clove garlic, minced", "1 small jalapeno, minced", "2 tbsp chopped cilantro", "Salt to taste"]'::jsonb,
 '["Halve and pit the avocados, scoop the flesh into a bowl.", "Mash to your preferred texture with a fork.", "Stir in lime juice, onion, tomato, garlic, jalapeno and cilantro.", "Season with salt and serve with tortilla chips."]'::jsonb,
 array['vegetarian','no-cook','mexican'], true),

('Beef Tacos', 'Weeknight ground beef tacos with a smoky spice blend.', 'Mexican', 'dinner', 10, 15, 4,
 '["500g ground beef", "1 onion, diced", "2 cloves garlic, minced", "1 tbsp chili powder", "1 tsp cumin", "1 tsp smoked paprika", "1/2 tsp oregano", "8 small taco shells or tortillas", "Shredded lettuce, cheese, salsa and sour cream to serve"]'::jsonb,
 '["Brown the beef with onion and garlic in a skillet, draining excess fat.", "Stir in chili powder, cumin, paprika and oregano, cook 2 minutes.", "Warm the taco shells or tortillas.", "Fill with the beef mixture and top with lettuce, cheese, salsa and sour cream."]'::jsonb,
 array['tacos','quick','mexican'], true),

('Margherita Pizza', 'A simple, classic pizza with tomato, mozzarella and basil.', 'Italian', 'dinner', 90, 15, 2,
 '["300g pizza dough", "1/2 cup tomato passata", "200g fresh mozzarella, torn", "Fresh basil leaves", "2 tbsp olive oil", "Salt to taste"]'::jsonb,
 '["Preheat oven as hot as it will go with a pizza stone or tray inside.", "Stretch the dough out on a floured surface into a round.", "Spread the passata over the dough, leaving a border for the crust.", "Scatter mozzarella over the top.", "Bake until the crust is golden and cheese is bubbling, 8-12 minutes.", "Top with fresh basil, a drizzle of olive oil, and a pinch of salt before serving."]'::jsonb,
 array['pizza','vegetarian','italian'], true),

('Pad Thai', 'Stir-fried rice noodles with shrimp, egg, tofu and a tangy tamarind sauce.', 'Thai', 'dinner', 20, 15, 3,
 '["200g flat rice noodles", "200g shrimp, peeled", "150g firm tofu, cubed", "2 eggs", "2 cloves garlic, minced", "3 tbsp fish sauce", "2 tbsp tamarind paste", "2 tbsp brown sugar", "2 cups bean sprouts", "3 green onions, chopped", "Crushed peanuts and lime wedges to serve"]'::jsonb,
 '["Soak rice noodles in warm water until pliable, then drain.", "Mix fish sauce, tamarind paste and brown sugar into a sauce.", "Heat oil in a wok, scramble the eggs and set aside.", "Stir-fry garlic, shrimp and tofu until shrimp is pink.", "Add noodles and sauce, toss to combine.", "Fold in the eggs, bean sprouts and green onions.", "Serve topped with crushed peanuts and lime wedges."]'::jsonb,
 array['noodles','seafood','thai'], true),

('Greek Salad', 'Crisp cucumbers, tomatoes, olives and feta with a lemon-oregano dressing.', 'Greek', 'lunch', 15, 0, 4,
 '["4 tomatoes, cut into wedges", "1 cucumber, sliced", "1 green bell pepper, sliced", "1/2 red onion, thinly sliced", "1 cup kalamata olives", "200g feta, sliced or cubed", "3 tbsp olive oil", "1 tbsp red wine vinegar", "1 tsp dried oregano", "Salt and pepper to taste"]'::jsonb,
 '["Combine tomatoes, cucumber, pepper, onion and olives in a large bowl.", "Top with the feta.", "Whisk together olive oil, vinegar, oregano, salt and pepper.", "Drizzle over the salad just before serving."]'::jsonb,
 array['salad','vegetarian','no-cook'], true),

('Chocolate Chip Cookies', 'Chewy on the inside, crisp on the edges — a classic favorite.', 'American', 'dessert', 15, 12, 24,
 '["225g unsalted butter, softened", "1 cup brown sugar", "1/2 cup white sugar", "2 eggs", "1 tsp vanilla extract", "2.75 cups flour", "1 tsp baking soda", "1 tsp salt", "2 cups chocolate chips"]'::jsonb,
 '["Preheat oven to 190C/375F.", "Cream butter with both sugars until fluffy.", "Beat in eggs and vanilla.", "Mix in flour, baking soda and salt until just combined.", "Fold in the chocolate chips.", "Scoop onto baking sheets and bake 10-12 minutes until edges are golden.", "Cool on the tray for a few minutes before transferring to a rack."]'::jsonb,
 array['dessert','baking','cookies'], true),

('Vegetable Stir Fry', 'A fast, colorful stir fry that works with whatever vegetables you have on hand.', 'Chinese', 'dinner', 15, 10, 3,
 '["1 broccoli head, cut into florets", "1 carrot, sliced", "1 bell pepper, sliced", "1 cup snap peas", "3 cloves garlic, minced", "1 tbsp grated ginger", "3 tbsp soy sauce", "1 tbsp oyster sauce", "1 tsp sesame oil", "2 tbsp vegetable oil", "Cooked rice to serve"]'::jsonb,
 '["Heat vegetable oil in a wok over high heat.", "Add garlic and ginger, stir-fry 30 seconds.", "Add the vegetables in order of how long they take to cook (carrot and broccoli first).", "Stir-fry until crisp-tender, 5-7 minutes.", "Add soy sauce, oyster sauce and sesame oil, toss to coat.", "Serve immediately over rice."]'::jsonb,
 array['vegetarian','quick','stir-fry'], true),

('French Onion Soup', 'Deeply caramelized onions in a rich broth, topped with melted cheese toast.', 'French', 'dinner', 15, 60, 4,
 '["4 large onions, thinly sliced", "3 tbsp butter", "1 tsp sugar", "1/2 cup dry white wine", "6 cups beef stock", "2 sprigs thyme", "1 bay leaf", "4 slices baguette", "1.5 cups grated Gruyere"]'::jsonb,
 '["Melt butter in a large pot, add onions and sugar.", "Cook over low-medium heat, stirring often, until deeply caramelized, about 40 minutes.", "Deglaze with the white wine, scraping up any browned bits.", "Add stock, thyme and bay leaf, simmer 20 minutes.", "Ladle into oven-safe bowls, top with a baguette slice and a generous pile of Gruyere.", "Broil until the cheese is bubbling and golden."]'::jsonb,
 array['soup','comfort-food','french'], true),

('California Roll', 'A beginner-friendly sushi roll with crab, avocado and cucumber.', 'Japanese', 'lunch', 40, 20, 4,
 '["2 cups sushi rice", "2.5 cups water", "1/3 cup rice vinegar", "2 tbsp sugar", "1 tsp salt", "6 sheets nori", "300g imitation crab or real crab meat", "1 avocado, sliced", "1 cucumber, cut into matchsticks", "Sesame seeds for coating"]'::jsonb,
 '["Rinse rice until water runs clear, then cook with the water.", "Mix rice vinegar, sugar and salt, fold into the warm cooked rice, then cool.", "Lay nori on a bamboo mat, spread rice evenly, flip so rice faces down.", "Lay crab, avocado and cucumber near one edge.", "Roll tightly using the mat, sealing the edge with a little water.", "Coat the roll in sesame seeds and slice into pieces with a wet, sharp knife."]'::jsonb,
 array['sushi','seafood','japanese'], true),

('Butter Chicken', 'Rich, mildly spiced tomato-butter curry with tender chicken.', 'Indian', 'dinner', 20, 35, 4,
 '["700g chicken thighs, cubed", "1 cup yogurt", "2 tsp garam masala", "1 tsp turmeric", "4 tbsp butter", "1 onion, diced", "3 cloves garlic, minced", "1 tbsp grated ginger", "1 can (400g) crushed tomatoes", "1 cup heavy cream", "1 tsp sugar", "Fresh cilantro to garnish"]'::jsonb,
 '["Marinate chicken in yogurt, 1 tsp garam masala and turmeric for at least 30 minutes.", "Sear the chicken in 2 tbsp butter until browned; set aside.", "In the same pot, melt remaining butter and saute onion, garlic and ginger.", "Stir in remaining garam masala, then the crushed tomatoes; simmer 10 minutes.", "Blend or mash the sauce smooth if desired, then return to the pot.", "Add cream, sugar and the chicken, simmer until cooked through.", "Garnish with cilantro and serve with rice or naan."]'::jsonb,
 array['curry','indian','comfort-food'], true),

('Ratatouille', 'A rustic French vegetable stew of eggplant, zucchini, peppers and tomato.', 'French', 'dinner', 25, 45, 4,
 '["1 eggplant, cubed", "2 zucchini, sliced", "1 bell pepper, chopped", "1 onion, chopped", "3 cloves garlic, minced", "1 can (400g) chopped tomatoes", "3 tbsp olive oil", "1 tsp dried herbes de Provence", "Fresh basil to garnish", "Salt and pepper to taste"]'::jsonb,
 '["Heat olive oil in a large pot and saute onion and garlic until soft.", "Add eggplant and cook a few minutes until starting to soften.", "Add zucchini and bell pepper, cook 5 more minutes.", "Stir in chopped tomatoes and herbes de Provence.", "Simmer uncovered, stirring occasionally, until vegetables are tender, about 30 minutes.", "Season with salt and pepper, garnish with basil, serve warm or at room temperature."]'::jsonb,
 array['vegetarian','vegan','french'], true),

('Banana Bread', 'A moist, classic banana bread that puts overripe bananas to good use.', 'American', 'dessert', 15, 55, 8,
 '["3 ripe bananas, mashed", "1/3 cup melted butter", "3/4 cup sugar", "1 egg, beaten", "1 tsp vanilla extract", "1 tsp baking soda", "Pinch of salt", "1.5 cups flour"]'::jsonb,
 '["Preheat oven to 175C/350F and grease a loaf pan.", "Mix mashed bananas with melted butter.", "Stir in sugar, egg and vanilla.", "Sprinkle baking soda and salt over the mixture and stir in.", "Fold in the flour until just combined.", "Pour into the loaf pan and bake 55-60 minutes until a toothpick comes out clean.", "Cool in the pan for 10 minutes before turning out."]'::jsonb,
 array['baking','dessert','breakfast'], true),

('Falafel Wrap', 'Crispy chickpea falafel with tahini sauce in a warm flatbread.', 'Middle Eastern', 'lunch', 25, 20, 4,
 '["2 cups cooked chickpeas", "1 small onion, chopped", "3 cloves garlic", "1/2 cup chopped parsley", "1 tsp cumin", "1 tsp coriander", "3 tbsp flour", "Oil for frying", "4 flatbreads", "2 tbsp tahini", "1 lemon, juiced", "Sliced tomato, cucumber and lettuce to serve"]'::jsonb,
 '["Pulse chickpeas, onion, garlic, parsley, cumin and coriander in a food processor until coarse and holding together.", "Mix in the flour, then shape into small patties or balls.", "Fry in oil until golden and crisp on all sides.", "Whisk tahini with lemon juice and a splash of water into a smooth sauce.", "Warm the flatbreads, fill with falafel, vegetables and tahini sauce."]'::jsonb,
 array['vegetarian','vegan','middle-eastern'], true),

('Miso Soup', 'A light, savory Japanese soup with tofu and seaweed.', 'Japanese', 'lunch', 10, 10, 4,
 '["4 cups dashi stock (or water with dashi granules)", "3 tbsp miso paste", "200g soft tofu, cubed", "2 tbsp dried wakame seaweed", "2 green onions, sliced"]'::jsonb,
 '["Bring the dashi stock to a gentle simmer, do not boil hard.", "Rehydrate the wakame in a small bowl of water, then drain.", "Ladle a little hot stock into a bowl, whisk in the miso paste until dissolved, then stir back into the pot.", "Add tofu and wakame, warm through gently.", "Garnish with green onions and serve immediately."]'::jsonb,
 array['soup','japanese','vegetarian'], true),

('Beef Bourguignon', 'Slow-braised beef in red wine with mushrooms, bacon and pearl onions.', 'French', 'dinner', 30, 150, 6,
 '["1.2kg beef chuck, cubed", "200g bacon lardons", "2 carrots, sliced", "1 onion, chopped", "3 cloves garlic, minced", "3 tbsp flour", "750ml red wine", "2 cups beef stock", "2 sprigs thyme", "1 bay leaf", "250g pearl onions", "250g mushrooms, halved", "2 tbsp butter"]'::jsonb,
 '["Brown the bacon in a large pot, remove and set aside.", "Sear the beef in batches in the bacon fat until browned; set aside.", "Saute carrots and onion in the same pot until softened.", "Stir in garlic and flour, cook 1 minute.", "Return beef and bacon to the pot, add wine, stock, thyme and bay leaf.", "Cover and simmer (or braise in a 160C/325F oven) for about 2 hours until beef is tender.", "In a separate pan, saute pearl onions and mushrooms in butter until golden, then stir into the stew for the final 15 minutes."]'::jsonb,
 array['beef','french','slow-cooked'], true),

('Pancakes', 'Fluffy, buttery breakfast pancakes made from scratch.', 'American', 'breakfast', 10, 15, 4,
 '["1.5 cups flour", "3.5 tsp baking powder", "1/4 tsp salt", "1 tbsp sugar", "1.25 cups milk", "1 egg", "3 tbsp melted butter", "Maple syrup to serve"]'::jsonb,
 '["Whisk together flour, baking powder, salt and sugar.", "In a separate bowl, whisk milk, egg and melted butter.", "Pour the wet ingredients into the dry and stir until just combined (small lumps are fine).", "Heat a lightly greased pan or griddle over medium heat.", "Pour batter in rounds and cook until bubbles form on top, then flip and cook until golden.", "Serve warm with maple syrup."]'::jsonb,
 array['breakfast','baking','vegetarian'], true),

('Caprese Salad', 'Fresh mozzarella, tomato and basil with olive oil and balsamic.', 'Italian', 'lunch', 10, 0, 4,
 '["4 large tomatoes, sliced", "300g fresh mozzarella, sliced", "Fresh basil leaves", "3 tbsp olive oil", "2 tbsp balsamic glaze", "Salt and pepper to taste"]'::jsonb,
 '["Arrange alternating slices of tomato and mozzarella on a platter.", "Tuck basil leaves between the slices.", "Drizzle with olive oil and balsamic glaze.", "Season with salt and pepper and serve immediately."]'::jsonb,
 array['salad','vegetarian','no-cook'], true),

('Chili Con Carne', 'A hearty, spiced beef and bean chili, perfect for a cold night.', 'American', 'dinner', 15, 45, 6,
 '["600g ground beef", "1 onion, diced", "2 cloves garlic, minced", "1 bell pepper, diced", "2 tbsp chili powder", "1 tsp cumin", "1 tsp smoked paprika", "1 can (400g) crushed tomatoes", "2 cans (400g each) kidney beans, drained", "1 cup beef stock", "Shredded cheese and sour cream to serve"]'::jsonb,
 '["Brown the beef in a large pot, draining excess fat.", "Add onion, garlic and bell pepper, cook until softened.", "Stir in chili powder, cumin and paprika, cook 1 minute.", "Add crushed tomatoes, beans and stock.", "Simmer uncovered, stirring occasionally, for 35-40 minutes until thickened.", "Serve topped with shredded cheese and sour cream."]'::jsonb,
 array['spicy','comfort-food','american'], true);
