--穹顶二层
local OLegendElfDomeSecondView = class("OLegendElfDomeSecondView", cc.Layer)

local OL_PlayAbleController = require("game.OutlandLegend.playAble.OLegendPlayAbleController").getInstance()
local OL_ElfDomeController = require("game.OutlandLegend.playAble.ElfDome.OLegendElfDomeController").getInstance()
local OL_BattleController = require("game.OutlandLegend.battle.OLegendBattleController").getInstance()

local BuffCell = class("BuffCell", cc.Layer)

function OLegendElfDomeSecondView:create()
    CCLoadSprite:call("loadDynamicResourceByName", "OLegend_Elf_face")
    CCLoadSprite:call("loadDynamicResourceByName", "OutlandLegend_enemyFace_face")
    local view = OLegendElfDomeSecondView.new()
    Drequire("game.OutlandLegend.playAble.ElfDome.OLegendElfDomeSecondView_ui"):create(view, 0)
    if view:initView() == false then
        return nil
    end
    return view
end

function OLegendElfDomeSecondView:ctor()
end

function OLegendElfDomeSecondView:initView()
    self.winSize = cc.Director:getInstance():getIFWinSize()
    self:setContentSize(cc.size(self.winSize.width, 420))
    self.ui.m_pLabelTTF7:setString(getLang("52903088"))
    self.ui.m_pLabelTTF11:setString(getLang("52903090"))

    self.buffMap = OL_ElfDomeController:getElfDomeModle():getElfDomeBuffMap()
    self.elfDomeConfig = OL_PlayAbleController:getPlayAbleModle():getOLegendElfDomeConfig()
    self:setGuidSpine(self.ui.m_itemAnimNode, 1)
    return true
end

function OLegendElfDomeSecondView:setGuidSpine(node, scale)
    node:removeAllChildren()
    local nodeRoot = cc.Node:create()

    local arr = {"skinparticle/yigui_tishiguang_a.plist", "skinparticle/yigui_tishiguang_b.plist"}
    local dpath = cc.FileUtils:getInstance():getWritablePath() .. "dresource/"
    for i = 1, #arr do
        local resName = dpath .. arr[i]
        local particle = ParticleController:call("createParticleForLua", resName)
        if particle then
            nodeRoot:addChild(particle)
        end
    end
    if scale then
        nodeRoot:setScale(scale)
    end
    node:addChild(nodeRoot)
    return nodeRoot
end

function OLegendElfDomeSecondView:setBossImgAnim()
    if self.isFirstCreat then
        return false
    end
    local function changeImageOpacityAndScale(image)
        self.ui.m_bossImg:setOpacity(0)
        self.ui.m_bossImg:setScale(0)
        local fadeIn = cc.FadeTo:create(0.5, 255)
        local scaleUp = cc.ScaleTo:create(0.5, 1)
        local spawn = cc.Spawn:create(fadeIn, scaleUp)
        self.ui.m_bossImg:runAction(spawn)
    end
    changeImageOpacityAndScale(self.ui.m_bossImg)
    self.isFirstCreat = true
end
function OLegendElfDomeSecondView:getViewContentSize()
    return self:getContentSize()
end

function OLegendElfDomeSecondView:updateView()
    self.ui.m_pLabelItemDes:setString(getLang("52903093"))
    self.ui.m_pNodeBack:setVisible(OL_ElfDomeController.canRetreat)
    if
        OL_BattleController:isEquipedByItem(
            self.elfDomeConfig.recommends[tostring(OL_ElfDomeController.DomeStage.Boss2)]
        )
     then
        self.ui.m_pNodeItemRoot:setVisible(false)
        self.ui.m_pNodeBoss:setVisible(true)
        self:setBossImgAnim()
    else
        self.ui.m_pNodeItemRoot:setVisible(true)
        self.ui.m_pNodeBoss:setVisible(false)
        self.isFirstCreat = false
    end

    local data =
        OLegendItemController:getInstance():getItemModle():getItemById(
        self.elfDomeConfig.recommends[tostring(OL_ElfDomeController.DomeStage.Boss2)]
    )
    local tbl = {}

    local equipment = {}
    equipment.itemId = self.elfDomeConfig.recommends[tostring(OL_ElfDomeController.DomeStage.Boss2)]

    if data then
        equipment.count = tonumber(data.info.count)
        equipment.uuid = data.info.uuid
        tbl = {itemId = equipment.itemId, type = 9, num = data.info.count}
        self.ui.m_pLabelNumIntelligence:setString(equipment.count)
    else
        equipment.count = 0
        tbl = {itemId = equipment.itemId, type = 9, num = 0}
        self.ui.m_pLabelNumIntelligence:setString(0)
    end

    LibaoCommonFunc.createItemInfoShow(tbl, self.ui.m_pNodeItem, 48, nil, nil, nil, true)
    self.ui.m_pNodeItem:getChildByTag(GOODS_BG_TAG):setVisible(false)

    self.ui.m_pLabelAlert:setString(getLang("52903263", OL_ElfDomeController.alertValue))
    --self.ui.m_pLabelAlert:setString(OL_ElfDomeController.alertValue)
    self:updateBuffCell()
end
function OLegendElfDomeSecondView:onEnter()
    gNotifierCenter:listen("outlandLegend_updateEquipment", self.updateView, self)
    gNotifierCenter:listen("outlandLegend_fightEnd", self.updateView, self)
    gNotifierCenter:listen("outlandLegend_close_updateInfo", self.playGetBuffAnim, self) -- 关闭结算界面 刷新buff效果
    self:updateView()
end

function OLegendElfDomeSecondView:onExit()
    gNotifierCenter:ignore("outlandLegend_updateEquipment", self.updateView, self)
    gNotifierCenter:ignore("outlandLegend_fightEnd", self.updateView, self)
    gNotifierCenter:ignore("outlandLegend_close_updateInfo", self.playGetBuffAnim, self)
end

function OLegendElfDomeSecondView:isTakeEffect(buffId)
end

function OLegendElfDomeSecondView:updateBuffCell()
    local buffList = self.elfDomeConfig.buffList
    if not self.buffList then
        self.buffList = {}
    end

    self.takeEffect = {}

    for _, v in pairs(OL_ElfDomeController.alertEffect or {}) do
        self.takeEffect[v] = v
    end
    -- self.isGoNecxt = true

    for index = 1, #buffList do
        local buffId = buffList[index]

        if not self.buffList[buffId] then
            local buffnode = BuffCell:create(self.buffMap[buffId])
            self.buffList[buffId] = buffnode
            self.ui["m_pNodeBuff" .. index]:addChild(buffnode)
        end
        local  isShow = self:isShowBuffId(buffId)
        if isShow then
            -- 等动画刷新节点
        else
            self.buffList[buffId]:refreshCell(self.takeEffect[buffId] ~= nil)
        end
        self.buffList[buffId]:addCardAnim(self.takeEffect[buffId] ~= nil)
    end
end

function OLegendElfDomeSecondView:isShowBuffId(buffId)
    for i, v in pairs(OL_ElfDomeController.newBuffIds) do
        if OL_ElfDomeController.newBuffIds[i] == buffId then
            return true
        end
    end
   return false
end

function OLegendElfDomeSecondView:playGetBuffAnim()
    -- 56062951
    for key, value in pairs(OL_ElfDomeController.newBuffIds) do
        if self.buffList[value] then
            self.buffList[value]:playCardAnim()
            self.buffList[value]:refreshCell(self.takeEffect[value] ~= nil)
        end
    end
    OL_ElfDomeController.newBuffIds = {}
end

function OLegendElfDomeSecondView:onButtonLevel()
    local function fun()
        if OL_ElfDomeController.phase == 4 or OL_ElfDomeController.phase == 5 then
            OL_ElfDomeController:requestChangePhase(OL_ElfDomeController.DomeStage.Default1)
        else
            OL_ElfDomeController:requestChangePhase(OL_ElfDomeController.DomeStage.Default)
        end
    end
    local str = getLang("52903774")
    -- if OL_ElfDomeController.canRetreat then
    --     str = getLang("52903778")
    -- end
    local dialog = YesNoDialog:call("show", str, cc.CallFunc:create(fun))
    dialog:call("showCancelButton")
end

function OLegendElfDomeSecondView:onButtonUse()
    if
        OL_BattleController:isEquipedByItem(
            self.elfDomeConfig.recommends[tostring(OL_ElfDomeController.DomeStage.Boss2)]
        )
     then
        return
    end

    local data =
        OLegendItemController:getInstance():getItemModle():getItemById(
        self.elfDomeConfig.recommends[tostring(OL_ElfDomeController.DomeStage.Boss2)]
    )
    if data then
        local count = 1
        local cmd = OLegendItemController:getInstance():getItemCmd()
        cmd:useTool(data.info.uuid, data.info.itemId, count)
    end
end
---------------------BuffCell-----------------------
function BuffCell:create(params)
    local view = BuffCell:new()
    utils.getExtendClass("Template_ui"):create(view, "ElfDomeBuffCell.ccbi", 0, nil, true, {"onButtonClick"})
    if view:initView(params) then
        return view
    end

    return nil
end

function BuffCell:initView(params)
    self.params = params

    -- local bgName  =  params.level > 0 and "jinglingqu_touxiangkuang2.png" or "jinglingqu_touxiangkuang1.png"

    return true
end

function BuffCell:onButtonClick()
    if not self.isTake then
        return false
    end
    local view = Drequire("game.OutlandLegend.playAble.ElfDome.OLegendElfDomeBuffDesView"):create(self.params)
    PopupViewController:addPopupView(view)
end
function BuffCell:refreshCell(isTake)
    self.isTake = isTake
    self.ui.m_pSpriteImg:setVisible(isTake)
    if isTake then
        local adSprSF = CCLoadSprite:call("getSF", self.params.pic .. ".png")
        if adSprSF then
            self.ui.m_pSpriteImg:setSpriteFrame(adSprSF)
        end
    end
end

function BuffCell:addCardAnim(isTake)
    if self.isReady then
        return false -- 避免刷新界面的时候重复添加
    end
    self.ui.m_cardAnimNode:removeAllChildren()
    local cardSpine = utils.createSpine("sk_oLegendElfDome_buffCard", "", "sk_oLegendElfDome_buffCard")
    if cardSpine then
        cardSpine:setTag(999)
        self.ui.m_cardAnimNode:addChild(cardSpine)
        --cardSpine:setPosition(7, -3)
        if isTake then
            cardSpine:setAnimation(0, "ani_2_loop", true)
        else
            self.ui.m_cardAnimNode:setVisible(false)
        end
        self.isReady = true
    end
end

function BuffCell:playCardAnim()
    self.ui.m_cardAnimNode:setVisible(true)
    local aniBtn = self.ui.m_cardAnimNode:getChildByTag(999)
    if aniBtn then
        aniBtn:setAnimation(0, "ani_1", false)
        aniBtn:registerSpineEventHandler(
            function(event)
                aniBtn:setAnimation(0, "ani_2_loop", true)
                --self:refreshCell(true)
            end,
            spEventType.SP_ANIMATION_COMPLETE
        )
    end
end

return OLegendElfDomeSecondView
