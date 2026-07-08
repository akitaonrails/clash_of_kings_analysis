-- @Author: yanwei
-- @Date: 2021-08-09 10:36:03
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-08-09 10:36:03
-- 快捷使用中的宠物技能页
local Utils = Drequire('game.formationTrain.utils.Utils')
local NCPetBaseInfo = Drequire('game.NightCity.nightPet.view.NCPetBaseInfo')
local NewActiveSkillPet = class('NewActiveSkillPet', cc.Node)
local CELL_WIDTH = 182		-- 单元格宽
local CELL_HEIGHT = 184		-- 单元格高

function NewActiveSkillPet:create(skillView)
    local view = NewActiveSkillPet.new()
    CCBLoadFile("NewActiveSkillPet", view)
    view:initView(skillView)
    return view
end

function NewActiveSkillPet:initView(skillView)
    registerNodeEventHandler(self)
    self.control = NCPetController:getInstance()
    self.petModel = self.control:getPetModel()
    self.m_skillView = skillView
    self.m_petTypes = {1, 2, 3}
    self.m_tabIdx = 1

    for i,v in ipairs(self.m_petTypes) do
        local dialog = NCPetBaseInfo:getPetTypeName(v)
        CCCommonUtilsForLua:setButtonTitle(self['m_htabButton'..i],  dialog)
    end

    self.m_skillableView = Utils.createMultiColTableView({parent = self.m_listNode, owner = self})
    self:updateView()
end

function NewActiveSkillPet:updateView()
    -- update
    self:updateTabs()

    self.m_skillList = self.petModel:getCommonSkillList(self.m_petTypes[self.m_tabIdx])
    Utils.reloadData(self.m_skillableView.m_tableView)
end

function NewActiveSkillPet:updateTabs()
    for i,v in ipairs(self.m_petTypes) do
        self['m_htabButton'..i]:setEnabled(self.m_tabIdx ~= i)
    end
end

function NewActiveSkillPet:gridAtIndex(tab, idx)
	-- 处理每一个gride
	local dataIdx = idx+1
	if dataIdx>#self.m_skillList then
		return
	end
	local cell = tab:dequeueGrid()
	if not cell then
		cell = Drequire('game.NightCity.nightPet.common.NewActiveSkillPetCell'):create(self.m_skillView)
	end
	cell:refreshCell(self.m_skillList[dataIdx], idx);
	return cell
end

function NewActiveSkillPet:numberOfCellsInTableView(tab)
	-- 一共多少cell
	return math.ceil(#self.m_skillList/3)
end

function NewActiveSkillPet:numberOfGridsInCell(tab)
	-- 一个cell有几个grade
	return 3
end

function NewActiveSkillPet:gridSizeForTable(tab, idx)
	-- 每个grade的size
	return CELL_WIDTH, CELL_HEIGHT
end

function NewActiveSkillPet:getListNode()
    -- 列表节点
    return self.m_listNode
end

function NewActiveSkillPet:onHTabButton1Click()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self.m_tabIdx = 1
    self:updateView()
end

function NewActiveSkillPet:onHTabButton2Click()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self.m_tabIdx = 2
    self:updateView()
end

function NewActiveSkillPet:onHTabButton3Click()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self.m_tabIdx = 3
    self:updateView()
end

function NewActiveSkillPet:onEnter()
    -- body
end

function NewActiveSkillPet:onExit()
    -- body
end

return NewActiveSkillPet