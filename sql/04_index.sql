-- URBANWATT - index
-- PostgreSQL crée automatiquement un index sur les clés primaires et UNIQUE,
-- mais PAS sur les clés étrangères.

-- I1. Historique d'un véhicule (Q3, Q6, Q16, Q26, Q31) et jointures véhicule -> sessions
CREATE INDEX idx_sessions_vehicule ON sessions_recharge (id_vehicule);

-- I2. Sessions d'une borne (Q17, Q30) et jointures borne -> sessions, donc station -> sessions
CREATE INDEX idx_sessions_borne ON sessions_recharge (id_borne);

-- I3. Incidents d'une borne (Q7, Q8, Q18, Q25)
CREATE INDEX idx_incidents_borne ON incidents (id_borne);

ANALYZE;
