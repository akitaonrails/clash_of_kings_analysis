local OLegendZombiesView = class("OLegendZombiesView", cc.Layer)

local OL_PlayAbleController = require("game.OutlandLegend.playAble.OLegendPlayAbleController").getInstance()
local OL_BattleController = require("game.OutlandLegend.battle.OLegendBattleController").getInstance()
local OL_ZombiesController = require("game.OutlandLegend.playAble.Zombies.OLegendZombiesController").getInstance()

function OLegendZombiesView:create()
    CCLoadSprite:call("loadDynamicResourceByName", "OLegend_Hide_face")

    local view = OLegendZombiesView.new()
    Drequire("game.OutlandLegend.playAble.Zombies.OLegendZombiesView_ui"):create(view, 0)
    if view:initView() == false then
        return nil
    end
    return view
end

function OLegendZombiesView:ctor()
end

function OLegendZombiesView:initView()
    self.winSize = cc.Director:getInstance():getIFWinSize()
    self:setContentSize(cc.size(self.winSize.width, 420))
    self.isFirstCreat = true

    self.zombiesConfig = OL_PlayAbleController:getPlayAbleModle():getOLegendZombiesConfig()

    self.fixItem = self.zombiesConfig.fixItems[1]

    self.useItemNum = 0
    local data = OLegendItemController:getInstance():getItemModle():getItemById(self.fixItem.itemId)
    local tbl = {}
    if data then
        tbl = {itemId = self.fixItem.itemId, type = 9, num = data.info.count}
    else
        tbl = {itemId = self.fixItem.itemId, type = 9, num = 0}
    end

    LibaoCommonFunc.createItemInfoShow(tbl, self.ui.m_picNode, 84, nil, self.ui.m_numLabel, nil, true)

    LibaoCommonFunc.createItemInfoShow(tbl, self.ui.m_pNodeCostItem, 24, nil, nil, nil, false)
    self.ui.m_pNodeCostItem:getChildByTag(GOODS_BG_TAG):setVisible(false)

    local recommendTable = {itemId = self.zombiesConfig.recommendItems, type = 9, num = 0}

    LibaoCommonFunc.createItemInfoShow(recommendTable, self.ui.m_pNodeIcon2, 48, nil, nil, nil, true)
    self.ui.m_pNodeIcon2:getChildByTag(GOODS_BG_TAG):setVisible(false)
    self.ui.m_pLabelTTF11:setString(getLang("52903090"))

    self:initProEffect()

    return true
end

function OLegendZombiesView:initProEffect()
    self.ui.m_pLabelFix:setString(getLang("52903266"))

    self.ui.m_nodeParticle:removeAllChildren(true)
    for i = 1, 3 do
        local particle = callItSelfCallFunc(LuaController, "createParticleForLua", "particle/gloryProgress")
        if particle then
            self.ui.m_nodeParticle:addChild(particle)
            particle:setPosition(CCPoint(0, 0))
            particle:setScale(1)
        end
    end
    self.ui.m_nodeParticle:setVisible(false)
    local redNum = (self.zombiesConfig.redProViewNum / 100) * OL_ZombiesController.hpMax
    local proScale = math.min(1, OL_ZombiesController.hp / OL_ZombiesController.hpMax)
    local proWidth = 0
    if OL_ZombiesController.hp <= redNum then
        self.ui.m_pSpritePro1:setVisible(false)
        self.ui.m_pSpritePro2:setVisible(true)
        self.ui.m_pSpritePro2:setScaleX(proScale)
        proWidth = self.ui.m_pSpritePro2:getContentSize().width
    else
        self.ui.m_pSpritePro1:setVisible(true)
        self.ui.m_pSpritePro2:setVisible(false)
        self.ui.m_pSpritePro1:setScaleX(proScale)
        proWidth = self.ui.m_pSpritePro1:getContentSize().width
    end
    self.ui.m_pLabelHp:setString(getLang("180037", OL_ZombiesController.hp, OL_ZombiesController.hpMax))
    if proScale > 0 and proScale < 1 and not OL_ZombiesController:isDefensive() then
        self.ui.m_nodeParticle:setPosition(
            (proScale * proWidth) - (proWidth / 2),
            self.ui.m_nodeParticle:getPositionY()
        )
        self.ui.m_nodeParticle:setVisible(true)
    else
        self.ui.m_nodeParticle:setVisible(false)
    end

    if proScale <= self.zombiesConfig.redProViewNum / 100 and OL_ZombiesController:isDefensive() then
        self:showRepairBossAnim()
    else
        self.ui.m_guiqiSpine:setVisible(false)
    end
end

function OLegendZombiesView:showRepairBossAnim()
    self.ui.m_guiqiSpine:setVisible(true)
    if not self.isFirstCreat then
        return false
    end
    local function getSpine(name, action)
        local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
        local json = rootPath .. name .. ".json"
        local atlas = rootPath .. name .. ".atlas"
        if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
            local animationObj = IFSkeletonAnimation:call("create", json, atlas)
            if animationObj then
                return animationObj
            end
        end
        return nil
    end
    self.ui.m_guiqiSpine:removeAllChildren()
    local guiqiAnim = getSpine("sk_oLegendZombies_guiqi", "animation")
    if guiqiAnim then
        guiqiAnim:setAnimation(0, "animation", true)
        guiqiAnim:setAnchorPoint(0.5, 1)
        guiqiAnim:setPosition(0, -220)
        self.ui.m_guiqiSpine:addChild(guiqiAnim)
        self.isFirstCreat = false
    end
end

function OLegendZombiesView:updateFixItems()
    local data = OLegendItemController:getInstance():getItemModle():getItemById(self.fixItem.itemId)
    local num = data and data.info.count or 0
    self.ui.m_numLabel:setString(num)
end

function OLegendZombiesView:getViewContentSize()
    return self:getContentSize()
end

function OLegendZombiesView:onButtonStart()
    if OL_ZombiesController:isDefensive() then
        -- local function confirmFunc()
        --     OL_ZombiesController:requestZombiesClose()
        -- end
        -- local dialog = YesNoDialog:show(getLang("52903272"), confirmFunc)
        -- dialog:call("showCancelButton")
        return false
    else
        local isEnoughHp = OL_ZombiesController.hp >= OL_ZombiesController.hpMax

        if isEnoughHp then
            local function confirmFunc()
                OL_ZombiesController:requestZombiesOpen()
            end
            local dialog = YesNoDialog:show(getLang("52903269"), confirmFunc) -- 52903269=是否开启防御？地窖中一大波敌人即将醒来。
            dialog:call("showCancelButton")
        else
            if self.useItemNum <= 0 then
                LuaController:flyHint("", "", getLang("102198"))
                return
            end
            OL_ZombiesController:requestZombiesRepairGate(self.useItemNum)
        end
    end
end
function OLegendZombiesView:updateView(key)
    -- if key == "push.outland.zombies" then
    --     local redNum = OL_ZombiesController.hpMax * 100 / OL_ZombiesController.hpMax
    --     if OL_ZombiesController.hp <= redNum then
    --         LuaController:flyHint("", "", getLang("52903188")) --地窖大门的耐久度所剩不多了。扭曲者们的血液似乎开始变得活跃了。
    --     end
    -- elseif key == "zombies.close" then
    --     LuaController:flyHint("", "", getLang("52903189")) --52903189=漫长的防御暂时告一段落。地窖入口一片狼藉。没有任何疑似感染者离开地窖，但我们无法确定地窖中是否还有疑似感染者和扭曲者。继续修复大门也许是最好的办法。
    -- elseif key == "zombies.open" then
    --     LuaController:flyHint("", "", getLang("52903187")) --52903186=地窖大门的耐久度已经达到最大值
    -- elseif key == "zombies.repair.gate" then
    --     if (OL_ZombiesController.hp >= OL_ZombiesController.hpMax) then
    --         LuaController:flyHint("", "", getLang("52903186")) --52903186=地窖大门的耐久度已经达到最大值
    --     else
    --         -- LuaController:flyHint("", "", getLang("52903185",OL_ZombiesController.hp))  --  52903185=你修复了地窖的大门。当前大门的耐久度为：{0}。
    --     end
    -- end

    self:updateFixItems()
    self:updateViewByState()
    if key == "zombies.repair.gate" or OL_ZombiesController:isDefensive() or key == "zombies.close" then
        self:refreshProEffet() -- 只有修复时刷新进度条
    end
end

function OLegendZombiesView:updateViewByState()
    local redNum = (self.zombiesConfig.redProViewNum / 100) * OL_ZombiesController.hpMax
    self.ui.m_pNodeBack:setVisible(false)
    if OL_ZombiesController:isDefensive() then
        local picFrame =
            (OL_ZombiesController.hp <= redNum) and "zigaocheng_shichaofangshou_bg_03.png" or
            "zigaocheng_shichaofangshou_bg_02.png"
        self.ui.m_pSpritebg:setSpriteFrame(picFrame)
        self.ui.m_pSpriteBtn1:setVisible(false)
        self.ui.m_pSpriteBtn2:setVisible((OL_ZombiesController.hp <= redNum))
        self.ui.m_pSpriteBtn3:setVisible(not (OL_ZombiesController.hp <= redNum))

        self.ui.m_pLabelDef:setVisible(true)
        self.ui.m_pLabelDef:setString(getLang("52903270"))
        self.ui.m_pNodeFix:setVisible(false)
        self.ui.m_pNodeCostItem:setVisible(false)
        self.ui.m_backBtnNode:setVisible(true)
        self.ui.m_pNodeItem:setVisible(true)
        self.ui.m_pNodeBack:setVisible(OL_ZombiesController.hp <= 0)
    else
        local picFrame =
            (OL_ZombiesController.hp == OL_ZombiesController.hpMax) and "zigaocheng_shichaofangshou_bg_02.png" or
            "zigaocheng_shichaofangshou_bg_01.png"
        self.ui.m_pSpritebg:setSpriteFrame(picFrame)

        self.ui.m_pSpriteBtn1:setVisible(true)
        self.ui.m_pSpriteBtn2:setVisible(false)
        self.ui.m_pSpriteBtn3:setVisible(false)

        local isEnoughHp = OL_ZombiesController.hp >= OL_ZombiesController.hpMax
        self.ui.m_pNodeFix:setVisible(not isEnoughHp)

        local num = (OL_ZombiesController.hpMax - OL_ZombiesController.hp) -- * self.fixItem.consume
        local costCount = math.ceil(num / self.zombiesConfig.fixNum)
        local itemData = OLegendItemController:getInstance():getItemModle():getItemById(self.fixItem.itemId)
        local itemNum = itemData and itemData.info.count or 0
        self.ui.m_pLabelCostNum:setString(math.min(costCount, itemNum))
        self.useItemNum = math.min(costCount, itemNum)

        self.ui.m_pLabelDef:setVisible(isEnoughHp)
        self.ui.m_pLabelDef:setString(getLang("52903268"))
        self.ui.m_pNodeCostItem:setVisible(true)
        self.ui.m_backBtnNode:setVisible(false)
        self.ui.m_pNodeItem:setVisible(false)
    end
    self:refreshItemNums()
end

function OLegendZombiesView:refreshItemNums()
    local data = OLegendItemController:getInstance():getItemModle():getItemById(self.zombiesConfig.recommendItems)
    if data then
        self.ui.m_pLabelNumIntelligence:setString(tonumber(data.info.count))
    else
        self.ui.m_pLabelNumIntelligence:setString(0)
    end
    self.ui.m_pSpriteSelect:setVisible(true)
    local proScale = math.min(1, OL_ZombiesController.hp / OL_ZombiesController.hpMax)
    if proScale > self.zombiesConfig.redProViewNum / 100 then
        self.ui.m_pSpriteSelect:setVisible(false)
    end
end

function OLegendZombiesView:refreshProEffet()
    self.ui.m_pLabelHp:setString(getLang("180037", OL_ZombiesController.hp, OL_ZombiesController.hpMax))

    -- local scale = math.min(1, OL_ZombiesController.hp / OL_ZombiesController.hpMax)
    local redNum = (self.zombiesConfig.redProViewNum / 100) * OL_ZombiesController.hpMax
    local proScale = math.min(1, OL_ZombiesController.hp / OL_ZombiesController.hpMax)
    local proWidth, desPosition = 0, 0
    if OL_ZombiesController.hp <= redNum then
        self.ui.m_pSpritePro1:setVisible(false)
        self.ui.m_pSpritePro2:setVisible(true)
        self.ui.m_pSpritePro2:setScaleX(proScale)
        proWidth = self.ui.m_pSpritePro2:getContentSize().width
        self.ui.m_pSpritePro2:runAction(cc.Sequence:create(cc.ScaleTo:create(0.4, proScale, 1)))
    else
        self.ui.m_pSpritePro1:setVisible(true)
        self.ui.m_pSpritePro2:setVisible(false)
        self.ui.m_pSpritePro1:setScaleX(proScale)
        proWidth = self.ui.m_pSpritePro1:getContentSize().width
        self.ui.m_pSpritePro1:runAction(cc.Sequence:create(cc.ScaleTo:create(0.4, proScale, 1)))
    end
    desPosition = cc.p((proScale * proWidth) - (proWidth / 2), self.ui.m_nodeParticle:getPositionY())
    -- 粒子
    if proScale > 0 and proScale < 1 and not OL_ZombiesController:isDefensive() then
        self.ui.m_nodeParticle:setVisible(true)
        self.ui.m_nodeClip:setContentSize(cc.size((proScale * 416) / 2, 60))

        local moveTo = cc.MoveTo:create(0.4, desPosition)
        local seq2 = cc.Sequence:create(moveTo, nil)
        self.ui.m_nodeParticle:stopAllActions()
        self.ui.m_nodeParticle:runAction(seq2)
    else
        self.ui.m_nodeParticle:setPositionX(self.ui.m_pSpritePro2:getPositionX())
        self.ui.m_nodeParticle:setVisible(false)
    end

    if proScale <= self.zombiesConfig.redProViewNum / 100 and OL_ZombiesController:isDefensive() then
        self:showRepairBossAnim()
    else
        self.ui.m_guiqiSpine:setVisible(false)
    end
end
function OLegendZombiesView:onEnter()
    gNotifierCenter:listen("outlandmini.zombies.update", self.updateView, self)
    gNotifierCenter:listen("outlandLegend_fightEnd", self.updateView, self)
    self:updateViewByState()
    --  gNotifierCenter:listen("outlandmini.zombies.repair.gate", self.updateView, self)
    --  gNotifierCenter:listen("outlandmini.zombies.close", self.updateView, self)
    --  gNotifierCenter:listen("outlandmini.zombies.open", self.updateView, self)
end

function OLegendZombiesView:onExit()
    gNotifierCenter:ignore("outlandmini.zombies.update", self.updateView, self)
    gNotifierCenter:ignore("outlandLegend_fightEnd", self.updateView, self)
    --  gNotifierCenter:ignore("outlandmini.zombies.repair.gate", self.updateView, self)
    --  gNotifierCenter:ignore("outlandmini.zombies.close", self.updateView, self)
    --  gNotifierCenter:ignore("outlandmini.zombies.open", self.updateView, self)
end

function OLegendZombiesView:openGhostsUpgradeView(type)
    local view = Drequire("game.OutlandLegend.playAble.Ghosts.OLegendGhostsUpgradeView"):create({selectId = type})
    PopupViewController:addPopupView(view)
end

function OLegendZombiesView:onUseButton2()
    if OL_BattleController:isEquipedByItem(self.zombiesConfig.recommendItems) then
        return
    end

    local proScale = math.min(1, OL_ZombiesController.hp / OL_ZombiesController.hpMax)
    if proScale > self.zombiesConfig.redProViewNum / 100 then
        LuaController:flyHint("", "", getLang("52903265"))
        return
    end

    local data = OLegendItemController:getInstance():getItemModle():getItemById(self.zombiesConfig.recommendItems)
    if not data then
        return
    end

    local count = 1
    local cmd = OLegendItemController:getInstance():getItemCmd()
    cmd:useTool(data.info.uuid, data.info.itemId, count)
end

function OLegendZombiesView:onButtonBack()
    local function confirmFunc()
        OL_ZombiesController:requestZombiesClose()
    end
    local dialog = YesNoDialog:show(getLang("52903272"), confirmFunc)
    dialog:call("showCancelButton")
end

return OLegendZombiesView
