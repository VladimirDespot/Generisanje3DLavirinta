module RjesavanjeLavirinta (rijesiLavirint, ispisiRjesenje) where

import qualified Data.Set as Set
import qualified Data.Map as Map
import GenerisanjeLavirinta (Celija, Lavirint, Dimenzije)

-- Susjedi za kretanje kroz vec izgradjen lavirint - pomak od tacno 1
-- u jednoj koordinati 
susjediZaPut :: Celija -> [Celija]
susjediZaPut (x,y,z) =
    [ (x+1,y,z), (x-1,y,z)
    , (x,y+1,z), (x,y-1,z)
    , (x,y,z+1), (x,y,z-1)
    ]

-- BFS pretraga najkraceg puta
-- izmedju dvije celije u vec generisanom lavirintu.
rijesiLavirint :: Lavirint -> Celija -> Celija -> Maybe [Celija]
rijesiLavirint lavirint start kraj
    | not (Set.member start lavirint) = Nothing
    | not (Set.member kraj lavirint)  = Nothing
    | start == kraj                   = Just [start]
    | otherwise = bfs [start] (Set.singleton start) (Map.singleton start start)
  where
    bfs :: [Celija] -> Set.Set Celija -> Map.Map Celija Celija -> Maybe [Celija]
    bfs [] _ _ = Nothing
    bfs (trenutna:red) posjeceni roditelji
      | trenutna == kraj = Just (rekonstruisiPut roditelji kraj)
      | otherwise =
          let novi = [ s | s <- susjediZaPut trenutna
                          , Set.member s lavirint
                          , not (Set.member s posjeceni) ]
              posjeceniNovi  = foldr Set.insert posjeceni novi
              roditeljiNovi  = foldr (\s m -> Map.insert s trenutna m) roditelji novi
          in bfs (red ++ novi) posjeceniNovi roditeljiNovi

    rekonstruisiPut roditelji celija
      | roditelji Map.! celija == celija = [celija]
      | otherwise = rekonstruisiPut roditelji (roditelji Map.! celija) ++ [celija]

-- Ispisuje lavirint sa oznacenim rjesenjem
ispisiRjesenje :: Dimenzije -> Lavirint -> [Celija] -> IO ()
ispisiRjesenje (s,v,d) lavirint put = mapM_ prikaziNivo nivoi
  where
    putSet = Set.fromList put
    start  = case put of (p:_) -> Just p; [] -> Nothing
    kraj   = case put of [] -> Nothing; _ -> Just (last put)

    nivoi  = [z | z <- [0 .. (if even d then d*2 else d*2-1)], even z]

    prikaziNivo z = do
        putStrLn $ "\nNIVO: " ++ show (z `div` 2 + 1)
        mapM_ (putStrLn . renderRed z) [0 .. v-1]
        putStrLn legenda

    renderRed z y = [ znak x y z | x <- [0 .. s-1] ]

    znak x y z
      | not (Set.member (x,y,z) lavirint) = '▓'
      | Just (x,y,z) == start             = 'S'
      | Just (x,y,z) == kraj              = 'K'
      | Set.member (x,y,z) putSet         = putZnak
      | gore && dole                      = 'B'
      | gore                              = 'U'
      | dole                              = 'D'
      | otherwise                         = ' '
      where
        gore = Set.member (x,y,z+1) lavirint
        dole = Set.member (x,y,z-1) lavirint

        -- Da li put stvarno prelazi gore/dole u ovoj celiji
        putGore = gore && Set.member (x,y,z+1) putSet && susjedNaPutu (x,y,z) (x,y,z+1)
        putDole = dole && Set.member (x,y,z-1) putSet && susjedNaPutu (x,y,z) (x,y,z-1)
        putZnak
          | putGore && putDole = '|'
          | putGore            = '^'
          | putDole            = 'v'
          | otherwise          = '.'

    -- provjerava da li su dvije celije susjedne po redoslijedu u listi 'put'
    susjedNaPutu a b = any parSusjeda (zip put (drop 1 put))
      where parSusjeda (p,q) = (p == a && q == b) || (p == b && q == a)

legenda = "S=pocetak  K=kraj  .=put  ^/v=put mijenja nivo  |=put prolazi kroz oba pravca  B/U/D=veze van puta"