local OLegendGhostsView = class("OLegendGhostsView", cc.Layer)
local RecommendItemCell = class("RecommendItemCell", cc.Layer)

local Utils = Drequire("game.formationTrain.utils.Utils")
local OL_Controller = require("game.OutlandLegend.OutlandLegendController").getInstance()
local OL_PlayAbleController = require("game.OutlandLegend.playAble.OLegendPlayAbleController").getInstance()
local OL_GhostsController = require("game.OutlandLegend.playAble.Ghosts.OLegendGhostsController").getInstance()
local OL_BattleController = require("game.OutlandLegend.battle.OLegendBattleController").getInstance()

function OLegendGhostsView:create()
    CCLoadSprite:call("loadDynamicResourceByName", "OLegend_Ghosts_face")
    CCLoadSprite:call("loadDynamicResourceByName", "OutlandLegend_enemyFace_face")

    local view = OLegendGhostsView.new()
    Drequire("game.OutlandLegend.playAble.Ghosts.OLegendGhostsView_ui"):create(view, 0)
    if view:initView() == false then
        return nil
    end
    return view
end

function OLegendGhostsView:ctor()
end

function OLegendGhostsView:initView()
    self.winSize = cc.Director:getInstance():getIFWinSize()
    self:setContentSize(cc.size(self.winSize.width, 420))
    self.ghostsConfig = OL_PlayAbleController:getPlayAbleModle():getOLegendGhostsConfig()
    self.itemArray = self.ghostsConfig.viewItems
    self.ui.m_pLabelTTF11:setString(getLang("52903090"))

    tolua.cast(self.ui.m_pClippingRectanglePro, "cc.ClippingRectangleNode")

    self.battleModle = OL_BattleController:getBattleModle()

    local touchLayer = cc.Layer:create()
    self:addChild(touchLayer)
    local function touchHandle(eventType, x, y)
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            return self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end
    touchLayer:registerScriptTouchHandler(touchHandle)
    touchLayer:setTouchEnabled(true)
    touchLayer:setSwallowsTouches(false)

    self:initSpine()
    self:initViewPoint()
    self:initWarTableView()
    self:requestViewByState()

    return true
end

function OLegendGhostsView:initSpine()
    local function getSpine(name)
        local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
        local json = rootPath .. name .. ".json"
        local atlas = rootPath .. name .. ".atlas"

        if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
            local animationObj = IFSkeletonAnimation:call("create", json, atlas)
            if animationObj then
                animationObj:setAnimation(0, "animation", true)
                return animationObj
            end
        end
        return nil
    end

    -- local spine_dayBtn = getSpine("sk_oLegendGhosts_day")
    -- self.ui.m_pNodeDay:addChild(spine_dayBtn)

    -- local spine_nightBtn = getSpine("sk_oLegendGhosts_night")
    -- self.ui.m_pNodeNight:addChild(spine_nightBtn)

    self.spine_pro1 = getSpine("sk_oLegendGhosts_pro1")
    self.spine_pro1:setScaleX(3.7)
    self.spine_pro2 = getSpine("sk_oLegendGhosts_pro2")
    self.spine_pro2:setScaleX(3.8)
    self.ui.m_pNodePro:addChild(self.spine_pro1)
    self.ui.m_pNodePro:addChild(self.spine_pro2)

    local proLight = utils.createSpine("sk_oLegendGhosts_proLight","ani_zi","sk_oLegendGhosts_proLight")
	if proLight then
        proLight:setPosition(45, 0)
		self.ui.m_proLightSpine:addChild(proLight)
	end

    local repairSpine = utils.createSpine("sk_oLegendGhosts_wallFix","animation","sk_oLegendGhosts_wallFix")
	if repairSpine then
        self.ui.m_repairSpine:addChild(repairSpine)
	end

end
function OLegendGhostsView:updateWallData()
    local WallData = OL_GhostsController.buildData[tostring(OL_GhostsController.BuildType.Wall)]
    self.ui.m_pLabelDurable:setString(getLang("150763", OL_GhostsController.wallDef, WallData.baseData.attribute))

    local scale = math.min(1, tonumber(OL_GhostsController.wallDef) / tonumber(WallData.baseData.attribute))
    self.ui.m_pScale9Pro1:setScaleX(scale)

    local isPlay = tonumber(OL_GhostsController.wallDef) < tonumber(WallData.baseData.attribute) and true or false
    if isPlay and OL_GhostsController:isDay() then
        self.ui.m_repairSpine:setVisible(true)
    else
        self.ui.m_repairSpine:setVisible(false)
    end
    self:refreshHpTips()
    self:refreshItemNums()
    self:setBuildImage()
end

function OLegendGhostsView:initViewPoint()
    self.stageList = {}
    local function getSpine(name)
        local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
        local json = rootPath .. name .. ".json"
        local atlas = rootPath .. name .. ".atlas"

        if cc.FileUtils:getInstance():isFileExist(atlas) and cc.FileUtils:getInstance():isFileExist(json) then
            local animationObj = IFSkeletonAnimation:call("create", json, atlas)
            if animationObj then
                animationObj:setAnimation(0, "animation", true)
                return animationObj
            end
        end
        return nil
    end

    local function getEnemyIcon(enemyId, type)
        local data = self.battleModle:getOLBattleEnemyInfo(enemyId)
        local node = cc.Node:create()

        local bg = CCLoadSprite:call("createSprite", "yiguilaixi_icon_04.png") -- ui_oLegend_kuang_m
        node:setScale(1):addChild(bg)

        local nodeSpine = getSpine((type == 1) and "sk_oLegendGhosts_point1" or "sk_oLegendGhosts_point2")
        nodeSpine:setTag(999)
        nodeSpine:setVisible(false)
        node:addChild(nodeSpine)

        local icon = CCLoadSprite:call("createSprite", data.icon .. ".png")
        icon:setScale(0.3)
        icon:setTag(888)
        node:addChild(icon)

        return node
    end

    self.porMax1 = self.ghostsConfig.stage
    self.porMax2 = self.ghostsConfig.proMax - self.ghostsConfig.stage

    for k, v in pairs(self.ghostsConfig.stageView) do
        for index = 1, #v do
            local data = {}

            data.info = v[index]

            local node = getEnemyIcon(v[index].enemyId, data.info.stageType)

            data.node = node
            if not self.stageList[k] then
                self.stageList[k] = {}
            end
            table.insert(self.stageList[k], data)

            local max = k == "1" and self.porMax1 or self.porMax2
            local pox = 330 * (data.info.stageNum / max)
            node:setPositionX(pox)

            self.ui.m_pNodeViewPoint:addChild(node)
        end
    end
end
function OLegendGhostsView:updateViewPoint()
    local type = (OL_GhostsController.phase > self.ghostsConfig.stage) and 2 or 1
    local max = (type == 1) and self.porMax1 or self.porMax2
    local stageList = (type == 1) and self.stageList["1"] or self.stageList["2"]
    local currPhase = 0

    if type == 1 then
        currPhase = OL_GhostsController.phase
    else
        currPhase = self.ghostsConfig.stage -- 要求二阶段进度条直接是满的
    end

    self.spine_pro1:setVisible(type == 1)
    self.spine_pro2:setVisible(type == 2)

    for k, v in pairs(self.stageList) do
        if k == tostring(type) then
            for index = 1, #v do
                local data = v[index]
                local isView = (currPhase == data.info.stageNum)
                local isGray = currPhase > data.info.stageNum and true or false
                if type == 2 then
                    isView = true -- 二阶段常亮
                    isGray = false
                end
                data.node:getChildByTag(999):setVisible(isView) --节点动效
                CCCommonUtilsForLua:call("setSpriteGray", data.node:getChildByTag(888), isGray) -- 已打过boss置灰
                data.node:setVisible(true)
            end
        else
            for index = 1, #v do
                local data = v[index]
                data.node:getChildByTag(999):setVisible(false)
                data.node:setVisible(false)
            end
        end
    end

end
function OLegendGhostsView:updateProView()
    self:updateWallData()
    local type = (OL_GhostsController.phase > self.ghostsConfig.stage) and 2 or 1
    local max = (type == 1) and self.porMax1 or self.porMax2
    local currPhase = 0
    if type == 1 then
        currPhase = OL_GhostsController.phase
    else
        -- currPhase = OL_GhostsController.phase - self.ghostsConfig.stage
        currPhase = self.ghostsConfig.stage -- 要求二阶段进度条直接是满的
    end

    local scale = math.min(1, currPhase / max)
    
    self:setLevelInfo(type)

    local rect = self.ui.m_pClippingRectanglePro:getClippingRegion()
    rect.width = 330 * scale
    self.ui.m_pClippingRectanglePro:setClippingRegion(rect)

    local proMaxHeight = self.ui.m_scaleProbg:getContentSize().width
    self.ui.m_proLightSpine:setPosition((scale * proMaxHeight), 0)
    self:updateViewPoint()
end

function OLegendGhostsView:setLevelInfo(type)
    if OL_GhostsController:isDay() then return false end
    local level = 1
    local cfg,richText = "",""
    local stageData = self.ghostsConfig.stageView[tostring(type)]
    self.ui.m_roundTextNode:removeAllChildren()
    for key, value in pairs(stageData) do
        if type == 1 then
            if value.stageNum > OL_GhostsController.phase then
                cfg = OL_BattleController:getBattleModle():getOLBattleEnemyInfo(value.enemyId)
                level = value.stageNum - OL_GhostsController.phase
                richText = IFHyperlinkText:call("create", getLang("52902872", level, getLang(cfg.name)), cc.size(640, 0))
                richText:setPosition(220, 0)
                break
            elseif value.stageNum == OL_GhostsController.phase then
                cfg = OL_BattleController:getBattleModle():getOLBattleEnemyInfo(value.enemyId)
                richText = IFHyperlinkText:call("create", getLang("52903889",getLang(cfg.name)), cc.size(640, 0))
                richText:setPosition(250, 0)
                break
            end
        else
            cfg = OL_BattleController:getBattleModle():getOLBattleEnemyInfo(value.enemyId)
            richText = IFHyperlinkText:call("create", getLang("52903889",getLang(cfg.name)), cc.size(640, 0))
            richText:setPosition(230, 0)
            break
        end
    end
    richText:setAnchorPoint(ccp(0.5, 0.5))
    self.ui.m_roundTextNode:addChild(richText)

end

function OLegendGhostsView:initWarTableView()
    if not self.m_tableView then
        self.m_tableView = cc.TableView:create(self.ui.m_pNodeList:getContentSize())
        self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_tableView:setDelegate()
        self.m_tableView:registerScriptHandler(
            function(tab, idx)
                return self:cellSizeForTable(tab, idx)
            end,
            cc.TABLECELL_SIZE_FOR_INDEX
        )
        self.m_tableView:registerScriptHandler(
            function(tab, idx)
                return self:tableCellAtIndex(tab, idx)
            end,
            cc.TABLECELL_SIZE_AT_INDEX
        )
        self.m_tableView:registerScriptHandler(
            function(tab)
                return self:numberOfCellsInTableView(tab)
            end,
            cc.NUMBER_OF_CELLS_IN_TABLEVIEW
        )
        self.ui.m_pNodeList:addChild(self.m_tableView)
    end
    self.m_tableView:reloadData()
end

function OLegendGhostsView:setBuildImage()
    for index = 1, 4 do
        local data = OL_GhostsController.buildData[tostring(index)]
        local img = CCLoadSprite:call("loadResource", data.baseData.lv_icon..".png")
        local opacity = (tonumber(data.baseData.level) > 0) and 255 or 100
        if index == OL_GhostsController.BuildType.Wall then
            self.ui.m_imgWall:setSpriteFrame(img)
            self.ui.m_imgWall:setOpacity(opacity)
        elseif index == OL_GhostsController.BuildType.Tower then
            self.ui.m_imgTower:setSpriteFrame(img)
            self.ui.m_imgTower:setOpacity(opacity)
        elseif index == OL_GhostsController.BuildType.Crossbow then
            self.ui.m_imgCrossbow:setSpriteFrame(img)
            self.ui.m_imgCrossbow:setOpacity(opacity)
        elseif index == OL_GhostsController.BuildType.Drum then
            self.ui.m_imgDrum:setSpriteFrame(img)
            self.ui.m_imgDrum:setOpacity(opacity)   
        end
    end
end

function OLegendGhostsView:cellSizeForTable(tab, idx)
    return 72, 72
end

function OLegendGhostsView:tableCellAtIndex(tab, idx)
    if idx >= #self.itemArray then
        return
    end

    local luaIndex = idx + 1

    local itemData = self.itemArray[luaIndex]

    local cell = tab:dequeueCell()

    if not cell then
        cell = RecommendItemCell:create() --默认为0
    end

    cell:refreshCell(itemData)

    return cell
end

function OLegendGhostsView:numberOfCellsInTableView()
    return #self.itemArray
end

function OLegendGhostsView:getViewContentSize()
    return self:getContentSize()
end

function OLegendGhostsView:requestViewByState(isPlay)
    self.ui.m_progressNode:setVisible(OL_GhostsController:isNight())
    self.ui.m_retreatNode:setVisible(OL_GhostsController:isNight())
    self.ui.m_pControlGo:setVisible(OL_GhostsController:isDay())

    local name = OL_GhostsController:isDay() and "yiguilaixi_bg_changjingbaitian.png" or "yiguilaixi_bg_changjing.png"
    self.ui.m_pNodeBg:removeAllChildren()

    local spriteBg = CCLoadSprite:createSprite(name)
    spriteBg:setAnchorPoint(ccp(0.5, 1))
    self.ui.m_pNodeBg:addChild(spriteBg)

    if isPlay and OL_GhostsController:isNight()then
        self.ui.m_proRunSpine:setVisible(true)
        if not self.proRunSpine then
            local proRunSpine = utils.createSpine("sk_oLegendGhosts_proRun","","sk_oLegendGhosts_proRun")
            if proRunSpine then
                self.proRunSpine = proRunSpine
                self.ui.m_proRunSpine:addChild(self.proRunSpine)
            else
                return false
            end 
        end
        self.proRunSpine:setAnimation(0, "animation", false)
        self.proRunSpine:registerSpineEventHandler(function(event) 
            self.ui.m_proRunSpine:setVisible(false)
        end, spEventType.SP_ANIMATION_COMPLETE)
        
    end
end

function OLegendGhostsView:pushOutlandGhost(tbl)
    if tbl then
        self:requestViewByState()
    end

    self:updateProView()
end

function OLegendGhostsView:refreshHpTips()
    local sta = OL_GhostsController:isNight()
    if OL_GhostsController.wallDef <= 0 and OL_GhostsController:isNight() then
        self.ui.m_pNodeBack:setVisible(true)
        gNotifierCenter:trigger("outlandLegend_playAble_update_fight_button")
    else
        self.ui.m_pNodeBack:setVisible(false)
    end
end
function OLegendGhostsView:refreshItemNums()
    Utils.reloadData(self.m_tableView)
end
function OLegendGhostsView:onEnter()
    gNotifierCenter:listen("outland_mini_ghost_open_close", self.requestViewByState, self)
    gNotifierCenter:listen("push.outland.ghost", self.pushOutlandGhost, self)
    gNotifierCenter:listen("outland_mini_ghost_repairWall", self.updateWallData, self)
    gNotifierCenter:listen("outland_mini_ghost_upgradeBuilding", self.updateWallData, self)
    gNotifierCenter:listen("outlandLegend_fightEnd", self.refreshItemNums, self)

    self:updateProView()
end

function OLegendGhostsView:onExit()
    gNotifierCenter:ignore("outland_mini_ghost_open_close", self.requestViewByState, self)
    gNotifierCenter:ignore("push.outland.ghost", self.pushOutlandGhost, self)
    gNotifierCenter:ignore("outland_mini_ghost_repairWall", self.updateWallData, self)
    gNotifierCenter:ignore("outland_mini_ghost_upgradeBuilding", self.updateWallData, self)
    gNotifierCenter:ignore("outlandLegend_fightEnd", self.refreshItemNums, self)
end

function OLegendGhostsView:openGhostsUpgradeView(type)
    local view = Drequire("game.OutlandLegend.playAble.Ghosts.OLegendGhostsUpgradeView"):create({selectId = type})
    PopupViewController:addPopupView(view)
end

function OLegendGhostsView:onButtonDrum()
    if OL_GhostsController:isDay() then
        self:openGhostsUpgradeView(OL_GhostsController.BuildType.Drum)
    else
        LuaController:flyHint("", "", getLang("52903761"))
    end
end

function OLegendGhostsView:onButtonCrossbow()
    if OL_GhostsController:isDay() then
        self:openGhostsUpgradeView(OL_GhostsController.BuildType.Crossbow)
    else
        LuaController:flyHint("", "", getLang("52903761"))
    end
end

function OLegendGhostsView:onButtonTower()
    if OL_GhostsController:isDay() then
        self:openGhostsUpgradeView(OL_GhostsController.BuildType.Tower)
    else
        LuaController:flyHint("", "", getLang("52903761"))
    end
end

function OLegendGhostsView:onButtonWall()
    if OL_GhostsController:isDay() then
        self:openGhostsUpgradeView(OL_GhostsController.BuildType.Wall)
    else
        LuaController:flyHint("", "", getLang("52903761"))
    end
end

function OLegendGhostsView:onButtonGo()
    OL_GhostsController:requestChangeGameState(1)
end

function OLegendGhostsView:onButtonBack()
    local function fun()
        OL_GhostsController:requestChangeGameState(0)
    end

    local dialog = YesNoDialog:call("show", getLang("52903887", OL_GhostsController.phase - 1), cc.CallFunc:create(fun))
    dialog:call("showCancelButton")
end

function OLegendGhostsView:onButtonInfo()
    local view =
        Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(
        getLang("52903174"),
        {title = getLang("681820")}
    )
    PopupViewController:addPopupView(view)
end
function OLegendGhostsView:onButtonSwitchState()
    if OL_GhostsController:isDay() then
        OL_GhostsController:requestChangeGameState(1)
    elseif OL_GhostsController:isNight() then
        local function fun()
            OL_GhostsController:requestChangeGameState(0)
        end

        local dialog =
            YesNoDialog:call("show", getLang("52903887", OL_GhostsController.phase - 1), cc.CallFunc:create(fun))
        dialog:call("showCancelButton")
    end
end

function OLegendGhostsView:onTouchBegan(x, y)
    if OL_GhostsController:isDay() then
        return false
    end
    if isTouchInside(self.ui.m_nodeTouchLayer, x, y) then
        local type = (OL_GhostsController.phase > self.ghostsConfig.stage) and 2 or 1
        for k, v in pairs(self.stageList) do
            for index = 1, #v do
                local data = v[index]
                local node = data.node:getChildByTag(888)
                local posX, posY = node:getPosition()
                if isTouchInside(node, x, y) and type == data.info.stageType then
                    local monsterInfo = data.info
                    OL_Controller:openMonsterDetailView(monsterInfo.enemyId)
                    return true
                end
            end
        end
    end

    return false
end

function OLegendGhostsView:onTouchMoved(x, y)
end

function OLegendGhostsView:onTouchEnded(x, y)
    --self:runAnimation()
end
---------------------RecommendItemCell-----------------------

function RecommendItemCell:create()
    local view = RecommendItemCell:new()
    utils.getExtendClass("Template_ui"):create(view, "OLegendItemCell.ccbi", 0, nil, true, nil)
    if view:init() then
        return view
    end

    return nil
end

function RecommendItemCell:init()
    return true
end

function RecommendItemCell:refreshCell(params)
    self.ui.m_pNodeNum:setVisible(true)
    self.itemId = params

    --m_numLabel
    self.ui.m_picNode:removeAllChildren()
    local data = OLegendItemController:getInstance():getItemModle():getItemById(self.itemId)
    local tbl = {}
    if data then
        tbl = {itemId = data.info.itemId, type = 9, num = data.info.count}
    else
        tbl = {itemId = self.itemId, type = 9, num = 0}
    end

    LibaoCommonFunc.createItemInfoShow(tbl, self.ui.m_picNode, 108, nil, self.ui.m_numLabel, nil, true)

    self:setScale(0.6)
end

return OLegendGhostsView
