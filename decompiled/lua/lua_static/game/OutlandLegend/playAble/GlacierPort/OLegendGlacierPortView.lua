local OLegendGlacierPortView = class("OLegendGlacierPortView", cc.Layer)
local RecommendItemCell = class("RecommendItemCell", cc.Layer)

local Utils = Drequire("game.formationTrain.utils.Utils")
local OL_Controller = require("game.OutlandLegend.OutlandLegendController").getInstance()
local OL_PlayAbleController = require("game.OutlandLegend.playAble.OLegendPlayAbleController").getInstance()
local OL_GlacierPortController = require("game.OutlandLegend.playAble.GlacierPort.OLegendGlacierPortController").getInstance()
local OL_BattleController = require("game.OutlandLegend.battle.OLegendBattleController").getInstance()
local OL_MapController = require('game.OutlandLegend.map.OLegendMapController').getInstance()

local acs_tab_1 = 1
local acs_tab_2 = 2

function OLegendGlacierPortView:create()
    CCLoadSprite:call("loadDynamicResourceByName", "OLegend_GlacierPort_face")
    CCLoadSprite:call("loadDynamicResourceByName", "OutlandLegend_enemyFace_face")

    local view = OLegendGlacierPortView.new()
    Drequire("game.OutlandLegend.playAble.GlacierPort.OLegendGlacierPortView_ui"):create(view, 0)
    if view:initView() == false then
        return nil
    end
    return view
end

function OLegendGlacierPortView:initView()
    self.winSize = cc.Director:getInstance():getIFWinSize()
    self:setContentSize(cc.size(self.winSize.width, 420))

    self.mapModule = OL_MapController:getMapModule()
    self.glacierPortConfig = OL_PlayAbleController:getPlayAbleModle():getGlacierPortConfig()
    self.glacierPortModule = OL_GlacierPortController:getGlacierPortModule()
    self.itemArray = self.glacierPortConfig.itemList

    self.isCanBuild = false
    self.isCanBattle = false
    self.isCanGo = false
    self.isFixDone = false
    self.isPlayBoomAnim = false
    self.currentTabIndex = acs_tab_1
    -- self.shipAnimPos_R = {{-5, -320},{0, -300},{-5, -302},{0, -300},{-6, -285}}
    self.ui.m_boomNode:setVisible(false)
    self.ui.m_shipImg:setVisible(false)
    self.ui.m_monsterImg:setVisible(false)
    self:initSpine()
    self:initTabView()
    self:initWarTableView()
    return true
end

-- enum class EUseBoneTransform {
--     NOTHING, 0
--     TRANSLATE_ONLY, 1
--     SCALE_ONLY, 2
--     TRANSLATE_AND_SCALE 3
-- };

function OLegendGlacierPortView:initSpine()
    
    -- "qjsxl"
    -- local waterAnim = utils.createSpine("sk_oLegendGlacier_water","","sk_oLegendGlacier_water")
    -- local waterAnim2 = utils.createSpine("sk_oLegendGlacier_water","","sk_oLegendGlacier_water")

    -- if waterAnim then
    --     self.waterAnim = waterAnim
    --     waterAnim:setAnimation(0, "DJshui", true)
    --     waterAnim2:setAnimation(0, "DJshui", true)
    --     self.ui.m_waterAnim:addChild(waterAnim)
    --     self.ui.m_PwaterAnim:addChild(waterAnim2)
    -- end

    -- local shipAnim = utils.createSpine("sk_oLegendGlacier_ship","","sk_oLegendGlacier_ship")
    -- local shipAnim2 = utils.createSpine("sk_oLegendGlacier_ship","","sk_oLegendGlacier_ship")
	-- if shipAnim then
    --     self.shipAnim = shipAnim
    --     -- shipAnim:call("addNodeToBone", "FD",self.ui.m_monsterImg,1)
    --     -- shipAnim2:call("addNodeToBone", "FD",self.ui.m_shipImg,1)
	-- 	self.ui.m_shipAnim:addChild(shipAnim)
    --     self.ui.m_PshipAnim:addChild(shipAnim2)
	-- end

    self.upgradeSpine = utils.createSpine("sk_oLegendGhosts_upgrate","animation","sk_oLegendGhosts_upgrate")
	if self.upgradeSpine then
        self.ui.m_upgradeSpine:addChild(self.upgradeSpine)
        self.upgradeSpine:registerSpineEventHandler(function(event) 
            self.ui.m_upgradeSpine:setVisible(false)
        end, spEventType.SP_ANIMATION_COMPLETE)
        self.ui.m_upgradeSpine:setVisible(false)
	end
    
end

function OLegendGlacierPortView:initTabView()
    self:refreshBtnStatus()
    self:initLeftTabView()
    self:initRightTabView()
    self:creatRightShipSpine(self.monsterIndex,"DJshui")
    self:updateTabView(self.currentTabIndex)
end

function OLegendGlacierPortView:updateTabView(tabIndex)

    if tabIndex == acs_tab_1 then
        self.ui.m_btnLeft:setEnabled(false)
        self.ui.m_btnRight:setEnabled(true)
        self.ui.m_buildNode:setVisible(true)
        self.ui.m_battleNode:setVisible(false)
        self.ui.m_buildBg:setVisible(true)
        self.ui.m_battleBg:setVisible(false)
        OL_GlacierPortController:setGlacierPortTabStatus(true)
        if self.isPlayBoomAnim then
            self.ui.m_boomNode:setVisible(false)
        end
        
    elseif tabIndex == acs_tab_2 then
        self.ui.m_btnLeft:setEnabled(true)
        self.ui.m_btnRight:setEnabled(false)
        self.ui.m_buildNode:setVisible(false)
        self.ui.m_battleNode:setVisible(true)
        self.ui.m_buildBg:setVisible(false)
        self.ui.m_battleBg:setVisible(true)
        OL_GlacierPortController:setGlacierPortTabStatus(false)
        if self.isPlayBoomAnim then
            self.ui.m_boomNode:setVisible(true)
        end
        
    end
    gNotifierCenter:trigger("outland_GlacierPort_switchTab")
end

function OLegendGlacierPortView:initLeftTabView()
    local mapData =  OLegendItemController:getInstance():getItemModle():getItemById(self.glacierPortConfig.gen)
    local mapTbl  = {}
    if mapData then 
        mapTbl = {itemId = mapData.info.itemId,type = 9, num = mapData.info.count}
    else
        mapTbl = {itemId = self.glacierPortConfig.gen,type = 9, num = 0}
    end
    LibaoCommonFunc.createItemInfoShow(mapTbl,self.ui.m_mapItemNode,90, nil,nil, nil, true)
    self.ui.m_mapItemNode:getChildByTag(GOODS_BG_TAG):setVisible(false)

    self.ui.m_buildCostItem:removeAllChildren()
    local data = OLegendItemController:getInstance():getItemModle():getItemById(self.glacierPortConfig.buildsCostId)
    local tbl = {}
    if data then
        tbl = {itemId = data.info.itemId, type = 9, num = data.info.count}
    else
        tbl = {itemId = self.glacierPortConfig.buildsCostId, type = 9, num = 0}
    end
    LibaoCommonFunc.createItemInfoShow(tbl, self.ui.m_buildCostItem, 50, nil, nil, nil, false)
    self.ui.m_buildCostItem:getChildByTag(GOODS_BG_TAG):setVisible(false)
    self.ui.m_buildCostNum:setString(tbl.num.."/"..self.glacierPortConfig.buildsCostNum)
    self.isCanBuild = tonumber(tbl.num) >= self.glacierPortConfig.buildsCostNum and true or false
    self.ui.m_buildCostNum:setColor(self.isCanBuild and cc.c3b(255,255,255) or cc.c3b(213,43,43))

    local imgIndex = self.glacierPortModule:getShipImgIndex()
    self:creatLeftShipSpine(imgIndex)
    self:setLeftKeyCount()
end

function OLegendGlacierPortView:refreshLeftItem()
    
    data =  OLegendItemController:getInstance():getItemModle():getItemById(self.glacierPortConfig.buildsCostId)
    if data then 
        count = data.info.count
    else
        count = 0
    end
    self.ui.m_buildCostNum:setString(count.."/"..self.glacierPortConfig.buildsCostNum)
    self.isCanBuild = tonumber(count) >= self.glacierPortConfig.buildsCostNum and true or false
    self.ui.m_buildCostNum:setColor(self.isCanBuild and cc.c3b(255,255,255) or cc.c3b(213,43,43))

    local imgIndex = self.glacierPortModule:getShipImgIndex()
    self:creatLeftShipSpine(imgIndex)
    self:setLeftKeyCount()
    Utils.reloadData(self.m_tableView)
end

function OLegendGlacierPortView:setLeftKeyCount()
    local count = 0
    local data =  OLegendItemController:getInstance():getItemModle():getItemById(self.glacierPortConfig.gen)
    if data then 
        count = tonumber(data.info.count)
    end
    self.isCanGo = count > 0 and true or false
    self.ui.m_mapName:setColor(self.isCanGo and cc.c3b(18,195,38) or cc.c3b(213,43,43))
    local str = self.isCanGo and getLang("350186") or getLang("350185")
    self.ui.m_mapName:setString(str)

    self.isFixDone = tonumber(OL_GlacierPortController.buildProgress) >= self.glacierPortConfig.fixCount and true or false
    local str1 = self.isFixDone and getLang("180132") or getLang("52904130")
    CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_btnBuild, str1)

    if self.isCanGo == false and self.isFixDone then
        self.ui.m_btnBuild:setEnabled(false)
    else
        self.ui.m_btnBuild:setEnabled(true)
    end

    self.ui.m_bulidItemNode:setVisible(not self.isFixDone)

end

function OLegendGlacierPortView:creatLeftShipSpine(index)
    self.ui.m_PwaterAnim:removeAllChildren()
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local skin_file = rootPath.."sk_oLegendGlacier_sailing.atlas"
    local skin_json = rootPath.."skinparticle/sk_oLegendGlacier_sailing.json"
    local aniName = "DJshui"
    local skin = "chuhang_chuan"..index
    local slot = "binghe_chuhang_chuan"..index
    local attachment = "binghe_chuhang_chuan"..index
    local marchNode = IFAvatarMarchSkNode:call("createWithJsonAndAtlas", skin_json, skin_file, aniName, skin, slot, attachment)
    if marchNode then
        self.ui.m_PwaterAnim:addChild(marchNode)
    end
end 

function OLegendGlacierPortView:initRightTabView()
    self.ui.m_battleCostItem:removeAllChildren()
    local data = OLegendItemController:getInstance():getItemModle():getItemById(self.glacierPortConfig.battleCostId)
    local tbl = {}
    if data then
        tbl = {itemId = data.info.itemId, type = 9, num = data.info.count}
    else
        tbl = {itemId = self.glacierPortConfig.battleCostId, type = 9, num = 0}
    end
    LibaoCommonFunc.createItemInfoShow(tbl, self.ui.m_battleCostItem, 50, nil, nil, nil, false)
    self.ui.m_battleCostItem:getChildByTag(GOODS_BG_TAG):setVisible(false)
    self.ui.m_battleCostNum:setString(tbl.num.."/"..self.glacierPortConfig.battleCostNum)
    self.isCanBattle = tonumber(tbl.num) >= self.glacierPortConfig.battleCostNum and true or false
    self.ui.m_battleCostNum:setColor(self.isCanBattle and cc.c3b(255,255,255) or cc.c3b(213,43,43))
    local groupId = OL_GlacierPortController.monsterGroupId
    self.oldGroupId = groupId
    local killCount = OL_GlacierPortController.actionCount
    local index,count = self.glacierPortModule:getMonsterGroupIndex(groupId)
    self.ui.m_monsterNum:setString(count - killCount)

    local monsterIcon = self.glacierPortConfig.monsterIcon[index]
    local img = CCLoadSprite:call("loadResource", "binghe_icon_qizhi"..index..".png")
    self.ui.m_groupIcon:setSpriteFrame(img)
    self.monsterIndex = index
    -- img = CCLoadSprite:call("loadResource", "binghe_lueduo_chuan"..index..".png")
    -- self.ui.m_monsterImg:setSpriteFrame(img)

    -- local shipPos = self.shipAnimPos_R[index]
    -- self.ui.m_shipAnim:setPosition(ccp(shipPos[1],shipPos[2]))

end

function OLegendGlacierPortView:refreshRightItem()
    local data = OLegendItemController:getInstance():getItemModle():getItemById(self.glacierPortConfig.battleCostId)
    local itemNum = 0
    if data then
        itemNum = data.info.count
    end
    self.ui.m_battleCostNum:setString(itemNum.."/"..self.glacierPortConfig.battleCostNum)
    self.isCanBattle = tonumber(itemNum) >= self.glacierPortConfig.battleCostNum and true or false
    self.ui.m_battleCostNum:setColor(self.isCanBattle and cc.c3b(255,255,255) or cc.c3b(213,43,43))

    local groupId = OL_GlacierPortController.monsterGroupId
    self.oldGroupId = groupId
    local killCount = OL_GlacierPortController.actionCount
    local index,count = self.glacierPortModule:getMonsterGroupIndex(groupId)
    self.ui.m_monsterNum:setString(count - killCount)

    local monsterIcon = self.glacierPortConfig.monsterIcon[index]
    local img = CCLoadSprite:call("loadResource", "binghe_icon_qizhi"..index..".png")
    self.ui.m_groupIcon:setSpriteFrame(img)
    self.monsterIndex = index
    -- img = CCLoadSprite:call("loadResource", "binghe_lueduo_chuan"..index..".png")
    -- self.ui.m_monsterImg:setSpriteFrame(img)

    -- local shipPos = self.shipAnimPos_R[index]
    -- self.ui.m_shipAnim:setPosition(ccp(shipPos[1],shipPos[2]))
    self:runNumberScaleAction(self.ui.m_monsterNum)
    Utils.reloadData(self.m_tableView)
end

function OLegendGlacierPortView:refreshBattleItem()
    local data = OLegendItemController:getInstance():getItemModle():getItemById(self.glacierPortConfig.battleCostId)
    local itemNum = 0
    if data then
        itemNum = data.info.count
    end
    self.ui.m_battleCostNum:setString(itemNum.."/"..self.glacierPortConfig.battleCostNum)
    self.isCanBattle = tonumber(itemNum) >= self.glacierPortConfig.battleCostNum and true or false
    self.ui.m_battleCostNum:setColor(self.isCanBattle and cc.c3b(255,255,255) or cc.c3b(213,43,43))
end

function OLegendGlacierPortView:creatRightShipSpine(index , animName)
    self.ui.m_waterAnim:removeAllChildren()
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/"
    local skin_file = rootPath.."sk_oLegendGlacier_loot.atlas"
    local skin_json = rootPath.."skinparticle/sk_oLegendGlacier_loot.json"
    local aniName = index == 2 and "DJshui_zy" or animName
    local skin = index == 2 and "" or ("lueduo_chuan"..index)
    local slot = index == 2 and "" or ("binghe_lueduo_chuan"..index)
    local attachment = index == 2 and "" or ("binghe_lueduo_chuan"..index)
    local marchNode = IFAvatarMarchSkNode:call("createWithJsonAndAtlas", skin_json, skin_file, aniName, skin, slot, attachment)
    if marchNode then
        self.waterAnim = marchNode
        self.ui.m_waterAnim:addChild(marchNode)
    end
end 

function OLegendGlacierPortView:playBoomAnim()
    self.isPlayBoomAnim = true
    self.ui.m_btnBattle:setEnabled(false)
    self.ui.m_boomNode:setVisible(true)
    self:refreshBattleItem()
    if not self.boomAnim then
        local boomAnim = utils.createSpine("sk_oLegendGlacier_boom","","sk_oLegendGlacier_boom")
        if boomAnim then
            self.boomAnim = boomAnim
            self.ui.m_boomAnim:addChild(boomAnim)
        end
    end
    if self.boomAnim then
        self.boomAnim:setAnimation(0, "animation", false)
        self.boomAnim:registerSpineEventHandler(function(event)
            self.isPlayBoomAnim = false
            self.ui.m_boomNode:setVisible(false)
            self:playMonsterShipAnim()
        end, spEventType.SP_ANIMATION_COMPLETE)
    end
end

function OLegendGlacierPortView:playMonsterShipAnim()
    self.ui.m_woundAnim:setVisible(true)
    if not self.woundAnim  then
        local woundAnim = utils.createSpine("sk_oLegendGlacier_wounded","","sk_oLegendGlacier_wounded")
        if woundAnim then
            self.woundAnim = woundAnim
            self.ui.m_woundAnim:addChild(woundAnim)
        end
    end

    if self.woundAnim then
        self.woundAnim:setAnimation(0, "animation", false)
        self.woundAnim:registerSpineEventHandler(function(event)
            self.ui.m_woundAnim:setVisible(false)
            playFireAnim()
            self:playMonsterShipMove()
        end, spEventType.SP_ANIMATION_COMPLETE)
    end
    function playFireAnim()
        self.ui.m_fireAnim:setVisible(true)
        if not self.fireAnim  then
            local fireAnim = utils.createSpine("sk_oLegendGlacier_fire","","sk_oLegendGlacier_fire")
            if fireAnim then
                self.fireAnim = fireAnim
                self.ui.m_fireAnim:addChild(fireAnim)
            end
        end
        if self.fireAnim then
            self.fireAnim:setAnimation(0, "animation", true)
        end
    end
end

function OLegendGlacierPortView:playMonsterShipMove()
    local groupId = OL_GlacierPortController.monsterGroupId
    local movePos = self.oldGroupId == "56053176" and cc.p(0,-450) or cc.p(-540, -320)
    if self.waterAnim then
        local animationObj = self.waterAnim:call("getAnimationObj")
        if self.monsterIndex == 2 then
            animationObj:setAnimation(0, "DJshui_zy", true)
        else
            animationObj:setAnimation(0, "QJshui", true)
        end
        local moveAction = cc.MoveTo:create(0.5, movePos)
        local fadeOut = cc.FadeTo:create(0.5, 0)
        local spawn1 = cc.Spawn:create(moveAction)
        local spawn2 = cc.Spawn:create(fadeOut)
        local seq1 = cc.Sequence:create(spawn1, cc.CallFunc:create(function ()
            self:shipGoBack()
        end))
        self.ui.m_monsterShipNode:runAction(seq1)
        -- self.ui.m_monsterImg:runAction(spawn2)
    end
end

function OLegendGlacierPortView:shipGoBack()
    if OL_GlacierPortController.monsterGroupId == "56053176" then  
        self.ui.m_monsterShipNode:setPosition(cc.p(0,-450))
    else
        self.ui.m_monsterShipNode:setPosition(cc.p(500, 130))
    end
    self.ui.m_fireAnim:setVisible(false)
    self:refreshRightItem()
    self:creatRightShipSpine(self.monsterIndex,"QJshui")
    local moveAction_1 = cc.MoveTo:create(1, cc.p(0, 0))
    local fadeIn = cc.FadeTo:create(1, 255)
    local spawn1 = cc.Spawn:create(moveAction_1)
    local spawn2 = cc.Spawn:create(fadeIn)
    local function enableButton()
        local animationObj = self.waterAnim:call("getAnimationObj")
        if self.monsterIndex == 2 then
            animationObj:setAnimation(0, "DJshui_zy", true)
        else
            animationObj:setAnimation(0, "DJshui", true)
        end
        self.ui.m_btnBattle:setEnabled(true)
    end
    local callfunc = cc.CallFunc:create(enableButton)
    local seq1 = cc.Sequence:create(spawn1, callfunc)
    self.ui.m_monsterShipNode:runAction(seq1)
    -- self.ui.m_monsterImg:runAction(spawn2)
end

function OLegendGlacierPortView:onBtnLeftClick( )
    self.currentTabIndex = acs_tab_1
    self:updateTabView(self.currentTabIndex)
end

function OLegendGlacierPortView:onBtnRightClick()
    self.currentTabIndex = acs_tab_2
    self:updateTabView(self.currentTabIndex)
end

function OLegendGlacierPortView:refreshBtnStatus()
    local status = self.mapModule:getMPointStatus(self.glacierPortConfig.gotoPointId)
    local isLocked = status == OL_MapController.MPointState.LOCKED

    self.ui.m_btnBuild:setVisible(isLocked)
    self.ui.m_btnGo:setVisible(not isLocked)
end

function OLegendGlacierPortView:onButtonBuild()
    if self.isCanGo and self.isFixDone then
        OL_GlacierPortController:requestSailing(OL_PlayAbleController.PlayAbleType.GLACIER_PORT)
        -- local view = Drequire("game.OutlandLegend.playAble.GlacierPort.OLegendNavigationView"):create()
	    -- PopupViewController:addPopupView(view)
        return true
    end
    if not self.isCanBuild then
        LuaController:flyHint("", "", getLang("102198")) 
        return false
    end
    if self.isFixDone then
        LuaController:flyHint("", "", getLang("103675")) 
        return false
    end
    if self.upgradeSpine then
        self.ui.m_upgradeSpine:setVisible(true)
        self.upgradeSpine:setAnimation(0, "animation", false)
    end
    OL_GlacierPortController:requestBuildShip()
end

function OLegendGlacierPortView:onButtonGo()
    local mapData = self.mapModule:getMapPointConfigById(self.glacierPortConfig.gotoPointId)
    local pointStr = mapData and getLang(mapData.area_name) or ""
    
    local function confirmFunc()
        gNotifierCenter:trigger("outlandLegend_force_change_point", {mPointId = self.glacierPortConfig.gotoPointId})
    end

    local dialog = YesNoDialog:show(getLang("52903586",pointStr), confirmFunc)
    dialog:call("showCancelButton")
end

function OLegendGlacierPortView:onButtonBattle()
    --self:playBoomAnim()
    if not self.isCanBattle then
        LuaController:flyHint("", "", getLang("102198")) 
        return false
    end
    OL_GlacierPortController:requestBattleMonster()
end

function OLegendGlacierPortView:onEnter()
    gNotifierCenter:listen("outland_GlacierPort_buildShip", self.refreshLeftItem, self)
    gNotifierCenter:listen("outland_GlacierPort_battleMonster", self.playBoomAnim, self)
    -- gNotifierCenter:listen("outland_GlacierPort_Sailing", self.refreshBtnStatus, self)
    gNotifierCenter:listen("outlandLegend_close_updateInfo", self.refreshItemNums, self)
    gNotifierCenter:listen("OLEGEND_BUY_SUCCESS", self.refreshItemNums, self)
end

function OLegendGlacierPortView:onExit()
    gNotifierCenter:ignore("outland_GlacierPort_buildShip", self.refreshLeftItem, self)
    gNotifierCenter:ignore("outland_GlacierPort_battleMonster", self.playBoomAnim, self)
    -- gNotifierCenter:ignore("outland_GlacierPort_Sailing", self.refreshBtnStatus, self)
    gNotifierCenter:ignore("outlandLegend_close_updateInfo", self.refreshItemNums, self)
    gNotifierCenter:ignore("OLEGEND_BUY_SUCCESS", self.refreshItemNums, self)
end

function OLegendGlacierPortView:initWarTableView()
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

function OLegendGlacierPortView:cellSizeForTable(tab, idx)
    return 72, 72
end

function OLegendGlacierPortView:tableCellAtIndex(tab, idx)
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

function OLegendGlacierPortView:numberOfCellsInTableView()
    return #self.itemArray
end

function OLegendGlacierPortView:getViewContentSize()
    return self:getContentSize()
end

function OLegendGlacierPortView:pushOutlandGhost(tbl)
    if tbl then
        
    end
end

function OLegendGlacierPortView:refreshItemNums()
    self:refreshLeftItem()
    self:refreshBattleItem()
    self:refreshRightItem()
    Utils.reloadData(self.m_tableView)
end

function OLegendGlacierPortView:runNumberScaleAction(node)

	local currScale = node:getScale()
	local scaleTo = cc.ScaleTo:create(0.2,1.3)
	local scaleTo1 = cc.ScaleTo:create(0.2,0.9)
	local scaleTo2 = cc.ScaleTo:create(0.2,currScale)

	local function callback()
		node:stopAllActions()
		node:setScale(currScale)
	end 

    local func = cc.CallFunc:create(callback)
	local sequence = cc.Sequence:create(scaleTo,scaleTo1,scaleTo2,func)
	node:runAction(sequence)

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

return OLegendGlacierPortView
