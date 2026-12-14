import qualified Data.Set as Set
import GenerisanjeLavirinta
import RjesavanjeLavirinta

main :: IO()
main = do 
    let dimenzije = (91,11,3)
    
    -- generisiLavirint dimenzije >>= ispisiLavirint dimenzije
    l <- generisiLavirint dimenzije

    putStrLn "================================== LAVIRINT =================================="
    ispisiLavirint dimenzije l
    
    let start = (1,1,0)
    kraj <- nasumicnaCelija l

    case rijesiLavirint l start kraj of
        Nothing  -> putStrLn "Put nije pronadjen."
        Just put -> do
            putStrLn $ "\n================================== RJESENJE (od " ++ show start ++ " do " ++ show kraj ++ ") =================================="
            ispisiRjesenje dimenzije l put

    
    -- generisiIspisi 91 11 3
