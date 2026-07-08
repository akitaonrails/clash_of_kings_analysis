-- @Author: yanwei
-- @Date: 2021-11-02 15:29:10
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-11-02 15:29:10
-- 军团技能属性详情
local NCPetArmySkillDetail = class('NCPetArmySkillDetail', PopupBaseView)
local Utils = Drequire('game.formationTrain.utils.Utils')

function NCPetArmySkillDetail:create(baseId)
    local view = NCPetArmySkillDetail.new()
    Drequire("game.NightCity.nightPet.view.NCPetArmySkillDetail_ui"):create(view, 0)
	if view:initView(baseId) then
		return view
	end
end

function NCPetArmySkillDetail:initView(baseId)
    self.control = NCPetController:getInstance()
    self.petModel = self.control:getPetModel()
    self.configModel = self.control:getConfigModel()
    self.m_baseId = baseId
    self.m_scrollView = Utils.createScrollView(self.ui.m_nodeList)
    self:updatePros()

    self.ui.m_titleLabel:setString(getLang('52236999'))-- 军团技能
    return true
end

function NCPetArmySkillDetail:updatePros()
    -- 属性
    local container = self.m_scrollView:getContainer()
    container:removeChildByTag(100)
    local root = cc.Node:create()
    container:addChild(root)
    root:setTag(100)

    local baseConfig = self.configModel:getNightPetConfigById(self.m_baseId)
    local groupId = baseConfig.armyskill_group
    local groupConfig = self.configModel:getNightPetSkillGroupById(groupId)
    -- name groupConfig.name
    local skillName = getLang(groupConfig.name)

    local rules = self.petModel:getArmySkillDesRule(self.m_baseId)
    local size = self.ui.m_nodeList:getContentSize()
    local pos = cc.p(0, 0)
    local space = 5
    local function createLbl(fontSize, color)
        local lbl = cc.Label:create()
        lbl:setAnchorPoint(cc.p(0,0))
        lbl:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
        lbl:setDimensions(size.width,0)
        lbl:setSystemFontSize(fontSize)
        lbl:setColor(color)
        return lbl
    end

    local function dealDesc(dialog, fontSize, color)
        -- 描述
        local lbl = createLbl(fontSize, color)
        lbl:setString(dialog)
        pos.y = pos.y-lbl:getContentSize().height
        lbl:setPosition(pos)
        root:addChild(lbl)
        pos.y = pos.y-space
    end

    -- des1
    local normalColor = cc.c3b(179,207,254)
    -- 52237467=魔物的技能可以升级后可进行进化，技能进化到不同阶段可获得新的属性或属性大幅度提升。
    dealDesc(getLang('52237467'), 18, normalColor)
    pos.y = pos.y-space*3
    dealDesc(getLang('52237468', skillName), 18, normalColor) -- 52237468={0}军团技能拥有以下效果（属性均显示当前阶段最大值）
    pos.y = pos.y-space*3
    local title_stage = {
        [1] = {dialog = getLang('52237469'), color = cc.c3b(61, 164, 198)}, --52237469=一阶段（初始激活）
        [2] = {dialog = getLang('52237470'), color = cc.c3b(156, 100, 174)}, --52237470=二阶段（需要魔物达到成长体）
        [3] = {dialog = getLang('52237471'), color = cc.c3b(208, 124, 68)} --52237471=三阶段（需要魔物达到完全体）
    }
    for i,v in ipairs(rules) do
        local title = title_stage[i] or title_stage[1]
        dealDesc(title.dialog, 20, title.color)
        pos.y = pos.y-space
        for i2,pro in ipairs(v) do
            local dialog = getLang(pro.dialog, unpack(pro.params))
            dealDesc(dialog, 18, normalColor)
        end
        pos.y = pos.y-space*3
    end
    root:setPosition(cc.p(0, -pos.y))
    local viewSize = self.m_scrollView:getViewSize()
    local contentSize = cc.size(viewSize.width, -pos.y)
    self.m_scrollView:setContentSize(contentSize)
    self.m_scrollView:setContentOffset(ccp(0, viewSize.height - contentSize.height));
end

function NCPetArmySkillDetail:onClickClose()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self:call('closeSelf')
end

function NCPetArmySkillDetail:onClickOK()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self:call('closeSelf')
end

return NCPetArmySkillDetail