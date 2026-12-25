// BR-245: A use case leads to each record a proposal adds or would cut off
// UC-236 §2b1: Send a proposal
// UC-194 §5b1: Agree to a proposal
MATCH (p:Proposal {id: $proposal}) WHERE $op IN ['propose', 'revise', 'agree']
MATCH (s:Record)-[:STATUS_CHANGE]->(x:StatusChange)
WHERE x.at <= datetime($version)
WITH p, s, x ORDER BY x.at DESC
WITH p, s, head(collect(x.status)) AS now
WITH p, collect(CASE WHEN now = 'Accepted' THEN s.id END) AS standing,
     collect(CASE WHEN now = CASE WHEN $op = 'agree' THEN 'Accepted' ELSE 'Proposed' END AND (p)-[:PROPOSES]->(s) THEN s.id END) AS proposed
CALL (p, proposed) {
  OPTIONAL MATCH (p)-[:PROPOSES]->(n:Record)-[:SUPERSEDES]->(o:Record) WHERE n.id IN proposed
  RETURN [y IN collect(DISTINCT o.id) WHERE y IS NOT NULL] AS superseded
}
CALL (p) {
  OPTIONAL MATCH (p)-[:RETIRES]->(o:Record)
  RETURN [y IN collect(DISTINCT o.id) WHERE y IS NOT NULL] AS retired
}
WITH p, standing, proposed, superseded, retired,
     [y IN standing WHERE NOT y IN superseded AND NOT y IN retired AND NOT y IN proposed] + proposed AS would
CALL (would) {
  MATCH (u:UC) WHERE u.id IN would
  RETURN collect(u.id) AS starts, [y IN collect(CASE WHEN u.level IN ['User goal', 'Summary'] THEN u.id END) WHERE y IS NOT NULL] AS roots
}
CALL (standing, superseded, retired) {
  OPTIONAL MATCH (o:Record)-[:HAS_SECTION*0..1]->()-[:CITES|USES|CALLS|IMPORTS|BELONGS_TO]->(t:Record)
  WHERE (o.id IN superseded OR o.id IN retired) AND (t.id IN standing OR ($op = 'agree' AND t.id IN retired)) AND NOT t.id IN superseded
    AND NOT (o)-[:SUPERSEDES]->(t)
  RETURN [y IN collect(DISTINCT t.id) WHERE y IS NOT NULL] AS cut
}
// docs/knowledge-base/a-reduce-whose-stages-each-match-a-pattern-walks-a-chain-of-as-many-edges-as-it-has-stages-in-relate-and-one-walk-from-the-use-cases-costs-less-than-one-from-each-record.org: A reduce whose stages each match a pattern walks a chain of as many edges as it has stages in Relate, and one walk from the use cases costs less than one from each record
WITH p, would, retired, proposed + [y IN cut WHERE NOT y IN proposed] AS targets,
     reduce(walk = {seen: starts, frontier: starts, led: roots}, i IN range(1, size(would)) |
       CASE WHEN size(walk.frontier) = 0 THEN walk
       ELSE reduce(step = {seen: walk.seen, frontier: [], led: walk.led}, next IN reduce(all = [], f IN walk.frontier |
              all + [(r:Record {id: f})-[:HAS_SECTION*0..1]->()-[:CITES|USES|CALLS|IMPORTS|BELONGS_TO]->(n:Record)
                     WHERE (n.id IN would OR n.id IN retired) AND NOT (r)-[:SUPERSEDES]->(n) | n.id]
                  + [(p)-[:MOVES]->(m:EdgeMove {record: f}) | m.successor]) |
              {seen: CASE WHEN next IN step.seen THEN step.seen ELSE step.seen + next END,
               frontier: CASE WHEN next IN step.seen OR NOT next IN would THEN step.frontier ELSE step.frontier + next END,
               led: CASE WHEN next IN step.led THEN step.led ELSE step.led + next END})
       END).led AS led
UNWIND targets AS target
WITH target, led WHERE NOT target IN led
RETURN target AS record
ORDER BY Ordering.cypher(record)
