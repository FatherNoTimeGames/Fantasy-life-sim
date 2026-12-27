extends RefCounted
## Balances belong to people. Dismissal and replacement never erase the debt.
var amounts := {}
var earned := 0
var received := 0

func balance(owner: int, worker: int) -> int:
	return amounts.get(owner,{}).get(worker,0)

func total() -> int:
	var result := 0
	for accounts in amounts.values():
		for amount in accounts.values():
			result += amount
	return result

func accrue(owner: int, worker: int, due: int, paid: int):
	assert(due>=paid and paid>=0)
	earned += due
	received += paid
	if due>paid:
		if not amounts.has(owner):
			amounts[owner] = {}
		amounts[owner][worker] = balance(owner,worker)+due-paid

func repay(owner: Dictionary, worker: Dictionary, reserve: int) -> int:
	var amount := mini(balance(owner.id,worker.id),maxi(0,owner.coins-reserve))
	if amount>0:
		owner.coins -= amount
		worker.coins += amount
		amounts[owner.id][worker.id] -= amount
		received += amount
	return amount
