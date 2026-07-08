local SkillController = class("SkillController")
local _instance = nil

function SkillController.getInstance()
    if not _instance then
    	_instance = SkillController.new()
    end

    return _instance
end

function SkillController.purge()
	if _instance then
		_instance = nil 
	end
end

function SkillController:ctor()

end

function SkillController:getGeneralInfo()
	local mapSG = GlobalData:call("shared"):getProperty("generals") --map<string,GeneralInfo>
    local info = table.firstvalue(mapSG)--GeneralInfo
    return info
    -- local tempSuperMap = info:getProperty("generalSkillMaps")
end

function SkillController:getGeneralSkillMaps()
	return self:getGeneralInfo():getProperty("generalSkillMaps")
end

function SkillController:getCurSkillList()
	local info = self:getGeneralInfo()
    local tempSuperMap = info:getProperty("generalSkillMaps")
    local curMapIdx = info:getProperty("curMapIdx")
    local curSkillList = tempSuperMap[curMapIdx]

    return curSkillList
end

return SkillController








