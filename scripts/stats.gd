extends RichTextLabel

func _ready():
	var dv = GLOBAL.thrust_total_kmss/1000.0 #bs
	var fuel = dv * 100 #just straight up bs lmao
	var dollars = GLOBAL.thrust_total_kmss *10000 #also bs
	self.text = "You used ~%d tons of fuel.\nWhich cost ~$%d.\n\n...so good job?" %[fuel,dollars]
