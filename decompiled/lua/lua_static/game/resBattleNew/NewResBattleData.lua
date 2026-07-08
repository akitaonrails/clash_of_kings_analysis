local data = {}

function data:parse( dataConfig )
	if nil == dataConfig then
		return
	end
	local new_resource_battle_base = dataConfig:objectForKey("new_resource_battle_base")
	if nil == new_resource_battle_base then
		return
	end
	self.minLv = new_resource_battle_base:valueForKey("k4"):intValue()
	MyPrint("parse success minLv ", minLv)
end

return data