-- @Author: yanwei
-- @Date: 2021-08-27 10:31:01
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-08-27 10:31:01
-- 宠物技能 查找玩家坐标
local PlayerSearchView = Drequire('game.Spy.PlayerSearchView')

local NCPetPlayerSearchView = class('NCPetPlayerSearchView', PlayerSearchView)

function NCPetPlayerSearchView:ctor(petId, skillId)
    Drequire("game.Spy.PlayerSearchView_ui"):create(self, 1)
    self.m_petId = petId
    self.m_skillId = skillId
    self:initView()
end

function NCPetPlayerSearchView:requestData(nickName)
	local cmd = Drequire("game.command.PlayerSearchCmd").createPetSkill("search.player.spy", tostring(nickName), 2, self.m_petId, self.m_skillId)
	cmd:sendAndRelease()
end

function NCPetPlayerSearchView:getDataBack( ref )
	local dict = dictToLuaTable(ref)
	if dict and dict.userDataList then
		local dataTbl = {}
		dataTbl.item = 212054 --侦查坐标的道具
		dataTbl.data = dict.userDataList
		if dict.spyType then
			dataTbl.spyType = dict.spyType
			dataTbl.petId = self.m_petId
			dataTbl.skillId = self.m_skillId
		end
		PopupViewController:call("removePopupView", self)
		local view = Drequire("game.NightCity.nightPet.common.NCPetPlayerSearchListView"):create(dataTbl, true)
		PopupViewController:addPopupView(view)
	else
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("9440163"))--9440163=未搜索到名字相应的领主
	end
end

return NCPetPlayerSearchView