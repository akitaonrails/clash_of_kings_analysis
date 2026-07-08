--穹顶一层
local OLegendElfDomeFirstView = class("OLegendElfDomeFirstView", cc.Layer)

local OL_Controller = require("game.OutlandLegend.OutlandLegendController").getInstance()
local OL_PlayAbleController = require("game.OutlandLegend.playAble.OLegendPlayAbleController").getInstance()
local OL_ElfDomeController = require("game.OutlandLegend.playAble.ElfDome.OLegendElfDomeController").getInstance()
local OL_BattleController = require("game.OutlandLegend.battle.OLegendBattleController").getInstance()

local HeadCell = class("HeadCell", cc.Layer)

function OLegendElfDomeFirstView:create()
    CCLoadSprite:call("loadDynamicResourceByName", "OLegend_Elf_face")
    CCLoadSprite:call("loadDynamicResourceByName", "OutlandLegend_enemyFace_face")

    local view = OLegendElfDomeFirstView.new()
    Drequire("game.OutlandLegend.playAble.ElfDome.OLegendElfDomeFirstView_ui"):create(view, 0)
    if view:initView() == false then
        return nil
    end
    return view
end

function OLegendElfDomeFirstView:ctor()
end

function OLegendElfDomeFirstView:initView()
    self.winSize = cc.Director:getInstance():getIFWinSize()
    self:setContentSize(cc.size(self.winSize.width, 420))
    self.elfDomeConfig = OL_PlayAbleController:getPlayAbleModle():getOLegendElfDomeConfig()
    self.ui.m_pLabelTTF11:setString(getLang("52903090"))
    self:setGuidSpine(self.ui.m_itemAnimNode, 1)
    return true
end

function OLegendElfDomeFirstView:setGuidSpine(node, scale)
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

function OLegendElfDomeFirstView:setBossImgAnim()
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

function OLegendElfDomeFirstView:getViewContentSize()
    return self:getContentSize()
end

function OLegendElfDomeFirstView:updateView()
    self:updateEnemy()
    self.ui.m_pNodeBack:setVisible(OL_ElfDomeController.canRetreat)
    self.ui.m_pNodeItem:removeAllChildren()

    if OL_ElfDomeController.phase == OL_ElfDomeController.DomeStage.Boss then
        self.ui.m_pLabelTTF7:setString(getLang("52903087"))
        self.ui.m_pLabelItemDes:setString(getLang("52903093"))

        self.ui.m_pNodeGo:setVisible(false)
        if
            OL_BattleController:isEquipedByItem(
                self.elfDomeConfig.recommends[tostring(OL_ElfDomeController.DomeStage.Boss)]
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
            self.elfDomeConfig.recommends[tostring(OL_ElfDomeController.DomeStage.Boss)]
        )
        local tbl = {}

        local equipment = {}
        equipment.itemId = self.elfDomeConfig.recommends[tostring(OL_ElfDomeController.DomeStage.Boss)]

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
    elseif OL_ElfDomeController.phase == OL_ElfDomeController.DomeStage.LittleMonster then
        --小怪1阶段 没有任何展示
        self.ui.m_pLabelTTF7:setString(getLang("52903087"))
        self.ui.m_pNodeGo:setVisible(false)
        self.ui.m_pNodeItemRoot:setVisible(false)
        self.ui.m_pNodeBoss:setVisible(false)
    elseif OL_ElfDomeController.phase == OL_ElfDomeController.DomeStage.LittleMonster2 then
        self.ui.m_pLabelTTF7:setString(getLang("52903087"))
        self.ui.m_pNodeGo:setVisible(self.isGoNecxt)
        self.ui.m_pNodeItemRoot:setVisible(false)
        self.ui.m_pNodeBoss:setVisible(false)
    end
end

function OLegendElfDomeFirstView:onButtonGo()
    if self.isGoNecxt then
        if OL_ElfDomeController.phase == OL_ElfDomeController.DomeStage.LittleMonster2 then
            local function fun()
                OL_ElfDomeController:requestChangePhase(OL_ElfDomeController.DomeStage.Boss2)
            end
            local dialog = YesNoDialog:call("show", getLang("52903779"), cc.CallFunc:create(fun))
            dialog:call("showCancelButton")
        end 
    end
end

function OLegendElfDomeFirstView:onButtonLevel()
    local function fun()
        if (OL_ElfDomeController.phase == 2 and OL_ElfDomeController.canRetreat) or OL_ElfDomeController.phase == 4 then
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
function OLegendElfDomeFirstView:onButtonUse()
    if OL_ElfDomeController.phase ~= OL_ElfDomeController.DomeStage.Boss then
        return false
    end
    if OL_BattleController:isEquipedByItem(self.elfDomeConfig.recommends[tostring(OL_ElfDomeController.DomeStage.Boss)]) then
        return false
    end

    local data =
        OLegendItemController:getInstance():getItemModle():getItemById(
        self.elfDomeConfig.recommends[tostring(OL_ElfDomeController.DomeStage.Boss)]
    )
    if data then
        local count = 1
        local cmd = OLegendItemController:getInstance():getItemCmd()
        cmd:useTool(data.info.uuid, data.info.itemId, count)
    end
end
function OLegendElfDomeFirstView:updateEnemy()
    local enemys = OL_ElfDomeController.monsters

    if not self.enemys then
        self.enemys = {}
    end

    self.isGoNecxt = true

    for index = 1, #enemys do
        local data = enemys[index]

        if not self.enemys[data.monsterId] then
            local enemyNode = HeadCell:create(data)
            local enemyData = {}
            enemyData.enemyNode = enemyNode
            enemyData.isFinish = false
            self.enemys[data.monsterId] = enemyData
            self.ui["m_pNodeHead" .. index]:addChild(enemyNode)
        end

        local isFinish = tonumber(data.killNum) >= tonumber(data.targetNum)
        self.isGoNecxt = self.isGoNecxt and isFinish
        self.enemys[data.monsterId].isFinish = isFinish
        self.enemys[data.monsterId].enemyNode:refreshCell(data)
    end
end
function OLegendElfDomeFirstView:onEnter()
    gNotifierCenter:listen("push.outland.elfTower", self.updateView, self)
    gNotifierCenter:listen("outlandLegend_updateEquipment", self.updateView, self)
    self:updateView()
end

function OLegendElfDomeFirstView:onExit()
    gNotifierCenter:ignore("push.outland.elfTower", self.updateView, self)
    gNotifierCenter:ignore("outlandLegend_updateEquipment", self.updateView, self)
end

---------------------HeadCell-----------------------
function HeadCell:create(params)
    local view = HeadCell:new()
    utils.getExtendClass("Template_ui"):create(view, "ElfMoorEnemyHeadCell.ccbi", 0, nil, true, nil)
    if view:initView(params) then
        return view
    end

    return nil
end

function HeadCell:initView(params)
    self.m_data = params
    local ememyData = OL_BattleController:getBattleModle():getOLBattleEnemyInfo(params.monsterId)
    -- local bgName  =  params.level > 0 and "jinglingqu_touxiangkuang2.png" or "jinglingqu_touxiangkuang1.png"
    local adSprSF = CCLoadSprite:call("getSF", ememyData.icon .. ".png")
    if adSprSF then
        self.ui.m_pSpriteImg:setSpriteFrame(adSprSF)
    end
    registerTouchHandler(self)
    return true
end

function HeadCell:refreshCell(params)
    -- if OL_ElfDomeController.phase == OL_ElfDomeController.DomeStage.Boss then
    --     params.killNum = params.targetNum
    -- end
    local isFinish = tonumber(params.killNum) >= tonumber(params.targetNum)
    local killNum = isFinish and tonumber(params.targetNum) or tonumber(params.killNum)
    self.ui.m_pLabelTTF7:setString(getLang("102173", killNum, params.targetNum))

    CCCommonUtilsForLua:setSpriteGray(self.ui.m_pSpriteImg, isFinish)

    self.ui.m_pSpriteFinish:setVisible(isFinish)
end

function HeadCell:onTouchBegan(x, y)
    if (isTouchInside(self.ui.m_pSpriteBg, x, y)) then
        self.m_tp = ccp(x, y)
        self.m_tt = GlobalData:call("getTimeStamp")
        return true
    end
    return false
end

function HeadCell:onTouchEnded(x, y)
    if ccpDistance(self.m_tp, ccp(x, y)) > 10 then
        return
    end
    if self.m_tt - GlobalData:call("getTimeStamp") > 0 then
        return
    end
    OL_Controller:openMonsterDetailView(self.m_data.monsterId)
end

return OLegendElfDomeFirstView
