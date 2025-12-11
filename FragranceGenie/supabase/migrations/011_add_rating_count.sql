-- Add rating_count column to fragrances table
ALTER TABLE public.fragrances
ADD COLUMN IF NOT EXISTS rating_count INTEGER;

-- Create index for rating count queries
CREATE INDEX IF NOT EXISTS idx_fragrances_rating_count ON public.fragrances(rating_count DESC);

