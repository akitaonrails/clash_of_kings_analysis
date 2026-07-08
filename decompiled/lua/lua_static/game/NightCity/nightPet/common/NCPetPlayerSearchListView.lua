-- @Author: yanwei
-- @Date: 2021-08-27 11:09:22
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-08-27 11:09:22
-- 宠物技能搜索列表
local PlayerSearchListView = Drequire('game.Spy.PlayerSearchListView')

local NCPetPlayerSearchListView = class('NCPetPlayerSearchListView', PlayerSearchListView)

function NCPetPlayerSearchListView:getDataCallBack(dict)
	local info = dictToLuaTable(dict)
	local dataTbl = {}
	dataTbl.time = info.time
	dataTbl.location = info.location
	dataTbl.name = self.select_name
	if tonumber(self.m_item) == 212054 then -- 位置侦查
		if dataTbl.location then
			local view = Drequire("game.Spy.LocationSpyView"):create(dataTbl)
			PopupViewController:addPopupView(view)
		else 
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("9440162"))--9440162=您查找的领主暂无坐标
		end
	elseif tonumber(self.m_item) == 212055 then -- 保护罩侦查
		local view = Drequire("game.Spy.ProtectionSpyView"):create(dataTbl)
		PopupViewController:addPopupView(view)
	end

	local control = NCPetController:getInstance()
    local petModel = control:getPetModel()
    info.baseId = self.m_info.petId
    info.groupId = self.m_info.skillId
    petModel:parseSkillUse(info)
    control:getNoticeCenter():trigger(NightCityEvents.NightPetSkillOnUse, info)
end

function NCPetPlayerSearchListView:onOkBtnClick(  )
	local function laFunc(dict)
		self:getDataCallBack(dict)
	end
	if nil == self.selectUserData then
		return
	else
		local cmd = Drequire("game.command.SpyCmd").createPetSkill("player.spy", tostring(self.select_name), tostring(self.select_uid), laFunc, 2, self.m_info.petId, self.m_info.skillId)
		cmd:sendAndRelease()
	end
end

return NCPetPlayerSearchListView