local GeneralManagerIns = class("GeneralManagerIns")
-- 领主技能补充类，因为GeneralManager已存在，所以不再生命为local

local _instance = nil
function GeneralManagerIns.getInstance()
    if _instance == nil then
        _instance = GeneralManagerIns.new()
        guiCommonGlobal.controllerAutoPurge(_instance)
    end
    return _instance
end

function GeneralManagerIns:purge(  )
	_instance = nil
end

function GeneralManagerIns:init()
	self.externSkillList = {}
end

function GeneralManagerIns:updateExternSkill(tbl)
	if self.externSkillList == nil then
		self.externSkillList = {}
	end
	if tbl.skills and #tbl.skills > 0 then
		for _, skill in pairs(tbl.skills) do
			-- 暂时只需要使用 display_value，所以不再保留多余的数据，但是仍使用table格式，便于扩展
			local tmp = {
				display_value = tostring(skill.display_value)
			}
			self.externSkillList[skill.skillId] = tmp
		end
	end
end

function GeneralManagerIns:getSkillDisvalueById(Sid)
	return self.externSkillList and self.externSkillList[Sid] and self.externSkillList[Sid].display_value
end

return GeneralManagerIns