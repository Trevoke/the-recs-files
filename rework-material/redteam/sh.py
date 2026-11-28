import relate, sys, re
db = relate.connect(sys.argv[1]); c = db.cursor()
c.execute("MATCH (u:UseCase) WHERE u.stakeholders IS NOT NULL RETURN u.id AS id, u.stakeholders AS s, u.primary_actor AS pa")
for r in c.fetchall():
    items = r['s']; bad = [i[:50] for i in items if not re.match(r"^(Planner|Operator|Reviewer|Guardian|Borrower)\s*[—:-]", i)]
    print(r['id'], "| items", len(items), "| no stakeholder named:", len(bad), bad[:3])
c.execute("MATCH (u:UseCase {id:'get-a-long-job-done-without-watching-it'})-[:HAS_EXTENSION]->(e) RETURN e.key AS k, e.order AS o ORDER BY o")
print([ (r['k'], r['o']) for r in c.fetchall()][-4:])
c.execute("MATCH (u:UseCase {id:'consult-a-resident-planner'})-[:HAS_EXTENSION]->(e) RETURN e.key AS k, e.order AS o ORDER BY o")
print([ (r['k'], r['o']) for r in c.fetchall()][-3:])
c.execute("MATCH (u:UseCase) WHERE u.primary_actor IS NULL RETURN u.goal_level AS l, collect(u.id) AS ids")
for r in c.fetchall(): print("no primary actor:", r['l'], len(r['ids']), r['ids'])
c.execute("MATCH (u:UseCase) WHERE u.scope IS NOT NULL RETURN u.id AS id, u.scope AS s")
print("scoped:", c.fetchall())
c.execute("MATCH (u:UseCase {id:'rework-a-workcell'})<-[:CALLS]-(a) RETURN a.id AS caller")
print("rework callers:", c.fetchall())
