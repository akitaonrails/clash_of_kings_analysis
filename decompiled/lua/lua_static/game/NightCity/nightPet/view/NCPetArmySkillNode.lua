-- @Author: yanwei
-- @Date: 2021-11-01 16:44:59
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-11-01 16:44:59
-- 军团技能
local NCPetBaseInfo = Drequire('game.NightCity.nightPet.view.NCPetBaseInfo')
local NCPetArmySkillNode = class('NCPetArmySkillNode', cc.Node)
local Utils = Drequire('game.formationTrain.utils.Utils')
local ArmySkillState = {
    Active = 0, --激活
    UpGrade = 1, -- 升级
    UpStage = 2, -- 进化
    Max = 3 -- 最大
}
function NCPetArmySkillNode:create(conSize)
    local node = NCPetArmySkillNode.new()
    CCBLoadFile('NCPetArmySkillNode', node, conSize)
    node:initView()
    return node
end

function NCPetArmySkillNode:initView()
    registerNodeEventHandler(self)
    self.control = NCPetController:getInstance()
    self.petModel = self.control:getPetModel()
    self.m_scrollView = Utils.createScrollView(self.m_nodeList)
    self.m_lblMax:setString(getLang('52237466')) --52237466=已满级
end

function NCPetArmySkillNode:updateView(petInfo)
    -- update 
    self.m_petInfo = petInfo
    local petObj = petInfo.petObj
    if not petObj then
        petObj = {baseConfig = petInfo.baseConfig}
    end
    self.m_armySkillInfo = self.petModel:getArmySkill(petObj)
    self.m_armySkillState = self.petModel:getArmySkillState(petObj)
    -- title
    -- 52237456=未激活
    -- 52237457=1阶段
    -- 52237458=2阶段
    -- 52237459=3阶段
    local groupConfig = self.m_armySkillInfo.groupConfig
    local title = {getLang(groupConfig.name), '('}
    local skillState = self.m_armySkillState.state
    if skillState == ArmySkillState.Active then
        table.insert(title, getLang('52237456'))
    else
        local stageDesc = {'52237457', '52237458', '52237459'}
        table.insert(title, getLang(stageDesc[self.m_armySkillState.nowStage]))
    end
    table.insert(title, ')')
    self.m_lblSkillName:setString(table.concat(title, ''))
    self.m_lblDesc:setString(getLang('52237460')) -- 52237460=与英雄签订契约后获得以下属性
    -- skill
    local armySkill = self.m_armySkillInfo.armySkill
    if not armySkill then
        armySkill = {
            level = 1,
            groupId = self.m_armySkillInfo.groupId
        }
    end
    NCPetBaseInfo:setPetSkillInfo({
        icon_skill = self.m_sprIcon,
    }, armySkill)
    CCCommonUtilsForLua:setSpriteGray(self.m_sprIcon, skillState == ArmySkillState.Active)
    local skillStage = self.m_armySkillState.nowStage
    local kuang = {
        [2] = 'chongwu_biankuang_07',
        [3] = 'chongwu_biankuang_06'
    }
    local show_kuang = kuang[skillStage]
    self.m_sprIconKuang:setVisible(not not show_kuang)
    if show_kuang then
        self.m_sprIconKuang:setSpriteFrame(CCLoadSprite:call("loadResource", show_kuang..'.png'))
    end
    -- desc
    -- 52237460=与英雄签订契约后获得以下属性
    self.m_lblDesc:setString(getLang('52237460'))
    self:updatePros()
    -- botton
    self.m_btnCommon:setEnabled(not not petInfo.petObj)
    local needStage = tonumber(self.m_armySkillState.needStage)
    local stage = 1
    if petInfo.petObj then
        stage = tonumber(petInfo.petObj.stage)
    end
    self.m_lblStageTip:setVisible(false)
    if stage<needStage and skillState~=ArmySkillState.Max then
        self.m_lblStageTip:setVisible(true)
        self.m_lblStageTip:setString(getLang('52237465', NCPetBaseInfo:getPetStageName(needStage)))-- 52237465=需要魔物达到{0}
    end 
    -- 52237461=激活
    -- 52237462=升级
    -- 52237464=进化
    self.m_nodeBtn:setVisible(skillState ~= ArmySkillState.Max)
    self.m_nodeMax:setVisible(skillState == ArmySkillState.Max)
    if skillState ~= ArmySkillState.Max then
        local dialog = {}
        dialog[ArmySkillState.Active] = '52237461'
        dialog[ArmySkillState.UpGrade] = '52237462'
        dialog[ArmySkillState.UpStage] = '52237464'
        self.m_lblBtn:setString(getLang(dialog[skillState]))
    end
    --52237463=升级进度
    self.m_lblProgress:setVisible(skillState ~= ArmySkillState.Active)
    if skillState ~= ArmySkillState.Active then
        local dialog = {getLang('52237463'),"(",self.m_armySkillState.nowLv,'/',self.m_armySkillState.maxLv,")"}
        self.m_lblProgress:setString(table.concat(dialog, ''))
    end
    -- items
    self.m_item:removeAllChildren()
    local armySkillUpCost = self.m_armySkillState.armySkillUpCost
    if skillState == ArmySkillState.Active then
        armySkillUpCost = self.m_armySkillState.armyskill_group_cost
    end
    if not string.isNilOrEmpty(armySkillUpCost) then
        self:updateItems(armySkillUpCost)
    end
    -- particles
    local showParticle = false
    if petInfo.petObj and (skillState == ArmySkillState.Active or skillState == ArmySkillState.UpStage) then
        if stage>=needStage and self.m_armySkillState.itemEnough then
            showParticle = true
        end
    end
    self.m_nodeBtnPar:removeAllChildren()
    if showParticle then
        for i = 1,  3 do
            local particle = Utils.createParticle('pets_cultivation_button'..i)
            self.m_nodeBtnPar:addChild(particle)
        end
    end

end

function NCPetArmySkillNode:updateItems(armySkillUpCost)
    -- 刷新道具展示
    armySkillUpCost = string.split(armySkillUpCost, '|')
    local root = cc.Node:create()
    local total = 0
    local space = 10
    for i,v in ipairs(armySkillUpCost) do
        local x = 0
        local node = cc.Node:create()
        --item
        local itemNode = cc.Node:create()
        local info = string.split(v, ';')
        local width = 40
        CCCommonUtilsForLua:createGoodsIcon(info[1], itemNode, cc.size(width, width))
        -- self.m_nodeItem:removeChildByTag(GOODS_BG_TAG)
        node:addChild(itemNode)
        itemNode:setPositionX(width/2)
        x = x+width

        --lbl
        local lbl = cc.Label:create()
        lbl:setSystemFontSize(18)
        lbl:setAnchorPoint(cc.p(0, 0.5))
        local count = Utils.getItemNum(info[1])
        local needCount = tonumber(info[2])
        lbl:setString(CC_ITOA_2K(count)..'/'..CC_CMDITOA(needCount))
        local color = cc.WHITE
        if count<needCount then
            color = cc.RED
        end
        lbl:setColor(color)
        node:addChild(lbl)
        lbl:setPositionX(x)
        x = x+lbl:getContentSize().width+3
        --add ICON_jiahao.png
        local menuItem = cc.ControlButton:create()
        menuItem:setPreferredSize(cc.size(38,38))
        menuItem:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite", "ICON_jiahao.png"), CCControlStateNormal);
        menuItem:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite", "ICON_jiahao.png"), CCControlStateHighlighted);
        menuItem:setAnchorPoint(cc.p(0, 0.5))
        menuItem:setZoomOnTouchDown(false)
        menuItem:setScale(0.7)
        menuItem:setPositionX(x)
        node:addChild(menuItem)
        menuItem:addHandleOfControlEvent(function(eventName, sender)
            self:onClickAdd(info[1])
        end, CCControlEventTouchUpInside)
        x = x+40

        root:addChild(node)
        node:setPositionX(total)
        if i ~= #armySkillUpCost then
           x = x+space 
        end
        total = total+x
    end
    self.m_item:addChild(root)
    root:setPositionX(-total/2)
end

function NCPetArmySkillNode:updatePros()
    -- 属性
    local container = self.m_scrollView:getContainer()
    container:removeChildByTag(100)
    local root = cc.Node:create()
    container:addChild(root)
    root:setTag(100)

    local size = self.m_nodeList:getContentSize()
    local normalColor = cc.c3b(179,207,254)
    local pos = cc.p(0, 0)
    local space = 5
    local dealHead = function (dialog)
        -- 处理标题
        local lbl = cc.Label:create()
        lbl:setString(getLang(dialog))
        lbl:setAnchorPoint(cc.p(0,0))
        lbl:setSystemFontSize(20)
        lbl:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
        lbl:setDimensions(size.width,0)
        pos.y = pos.y-lbl:getContentSize().height
        lbl:setPosition(pos)
        root:addChild(lbl)
        pos.y = pos.y-space
    end
    local dealPros = function (pros)
        --处理内容
        if table.isNilOrEmpty(pros) then
            return
        end
        for i, v in ipairs(pros) do
            local lbl = cc.Label:create()
            lbl:setString(getLang(v.dialog, unpack(v.params)))
            lbl:setAnchorPoint(cc.p(0,0))
            lbl:setColor(normalColor)
            lbl:setSystemFontSize(18)
            lbl:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
            lbl:setDimensions(size.width,0)
            pos.y = pos.y-lbl:getContentSize().height
            lbl:setPosition(pos)
            root:addChild(lbl)
            pos.y = pos.y-space
        end
    end
    -- 350117=属性加成
    -- 350118=下一级属性  
    local armySkill = self.m_armySkillInfo.armySkill
    local level = 1
    if armySkill then
        level = tonumber(armySkill.level)
    end
    dealHead('350117')
    local pros = self.petModel:getArmySkillDes(self.m_armySkillInfo.groupId, level)
    dealPros(pros)
    -- next
    pros = self.petModel:getArmySkillDes(self.m_armySkillInfo.groupId, level+1)
    local skillState = self.m_armySkillState.state
    if pros and skillState~=ArmySkillState.Active then
        pos.y = pos.y+space
        local arrow = CCLoadSprite:call("createSprite", "chongwu_02.png")
        pos.y = pos.y-arrow:getContentSize().height
        arrow:setAnchorPoint(cc.p(0.5, 0))
        root:addChild(arrow)
        arrow:setPosition(cc.p(size.width/2, pos.y))
        dealHead('350118')
        dealPros(pros)
    end
    -- scrollview
    root:setPosition(cc.p(0, -pos.y))
    local viewSize = self.m_scrollView:getViewSize()
    local contentSize = cc.size(viewSize.width, -pos.y)
    self.m_scrollView:setContentSize(contentSize)
    self.m_scrollView:setContentOffset(ccp(0, viewSize.height - contentSize.height));
end

function NCPetArmySkillNode:showSkillAni()
    -- 技能动画
    self.m_nodeSkillPar:removeAllChildren()
    for i = 1,  3 do
        local particle = Utils.createParticle('pets_cultivation_skill'..i)
        self.m_nodeSkillPar:addChild(particle)
    end
end

function NCPetArmySkillNode:onClickAdd(itemId)
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    local view = Drequire("game.CommonPopup.ItemGetMethodView"):create(itemId)
	if view then
		PopupViewController:call("addPopupView", view)
    end
end

function NCPetArmySkillNode:onClickBtn()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    -- 点击
    -- stage
    local needStage = tonumber(self.m_armySkillState.needStage)
    local stage = 1
    if self.m_petInfo.petObj then
        stage = self.m_petInfo.petObj.stage
        stage = tonumber(stage)
    end
    if stage<needStage then
        -- 52237465=需要魔物达到{0}
        local dialog = getLang('52237465', NCPetBaseInfo:getPetStageName(needStage))
        CCCommonUtilsForLua:call("flyHint", "", "", dialog)
        return
    end
    -- items
    local itemEnough = self.m_armySkillState.itemEnough
    if not itemEnough then
         -- 102198=道具不足
         CCCommonUtilsForLua:call("flyHint", "", "", getLang('102198'))
         return
    end

    local cmdManager = self.control:getCmdManager()
    local baseId = self.m_petInfo.petObj.baseId
    local groupId = self.m_armySkillInfo.groupId
    local skillState = self.m_armySkillState.state
    if skillState == ArmySkillState.Active then
        cmdManager:reqArmySkillActive(baseId, groupId)
    elseif skillState == ArmySkillState.UpGrade then
        cmdManager:reqArmySkillUpgrade(baseId, groupId)
    elseif skillState == ArmySkillState.UpStage then
        cmdManager:reqArmySkillUpstage(baseId, groupId)
    end
end

function NCPetArmySkillNode:onClickInfor()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    -- 说明
    local view = Drequire('game.NightCity.nightPet.view.NCPetArmySkillDetail'):create(self.m_petInfo.baseId)
    PopupViewController:addPopupView(view)
end

function NCPetArmySkillNode:onActive(tbl)
    -- 激活
    self:showSkillAni()
    self:updateView(self.m_petInfo)
end

function NCPetArmySkillNode:onUpgrade(tbl)
    -- 升级
    self:updateView(self.m_petInfo)
end

function NCPetArmySkillNode:onUpstage(tbl)
    -- 进阶
    self:showSkillAni()
    self:updateView(self.m_petInfo)
end

function NCPetArmySkillNode:onToolChange(tbl)
    -- 道具数量变化
    self:updateView(self.m_petInfo)
end

function NCPetArmySkillNode:onEnter()
    self.control:getNoticeCenter():listen(NightCityEvents.NightPetArmySkillOnActive, self.onActive, self)
    self.control:getNoticeCenter():listen(NightCityEvents.NightPetArmySkillOnUpgrade, self.onUpgrade, self)
    self.control:getNoticeCenter():listen(NightCityEvents.NightPetArmySkillOnUpstage, self.onUpstage, self)
    registerScriptObserver(self,self.onToolChange, MSG_TOOL_CHANGE)
end

function NCPetArmySkillNode:onExit()
    -- body
    self.control:getNoticeCenter():ignoreScope(self)
    unregisterScriptObserver(self, MSG_TOOL_CHANGE)
end

return NCPetArmySkillNode