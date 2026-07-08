local OLegendGhostsUpgradeView = class("OLegendGhostsUpgradeView", PopupBaseView)

local OL_GhostsContoller = require("game.OutlandLegend.playAble.Ghosts.OLegendGhostsController").getInstance()
local OL_PlayAbleController = require("game.OutlandLegend.playAble.OLegendPlayAbleController").getInstance()

local ConstItemCell = class("ConstItemCell", cc.Layer)

function OLegendGhostsUpgradeView:create(params)
    local view = OLegendGhostsUpgradeView.new()
    Drequire("game.OutlandLegend.playAble.Ghosts.OLegendGhostsUpgradeView_ui"):create(view, 0)
    if view:initView(params) == false then
        return nil
    end
    return view
    --   if view:initView() then return view end
end

function OLegendGhostsUpgradeView:ctor()
end

function OLegendGhostsUpgradeView:initTableView()
    if not self.m_tableView then
        self.m_tableView = cc.TableView:create(self.ui.m_pNodeList:getContentSize())
        self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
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

--miniMap
function OLegendGhostsUpgradeView:initView(params)
    self.currSelectIndex = 0

    self:registerTouch()
    self.ghostsConfig = OL_PlayAbleController:getPlayAbleModle():getOLegendGhostsConfig()
    self.ghostsBuild = OL_GhostsContoller:getGhostsModle():getOLegendGhostsBuild()
    self.ui.m_pLabelTTF6:setString(getLang("3100112"))
    self.ui.m_pLabelTittle:setString(getLang("52903128"))
    self:initSpine()
    self:initButton(params.selectId or 1)
    return true
end

function OLegendGhostsUpgradeView:initSpine()
    self.upgradeSpine = utils.createSpine("sk_oLegendGhosts_upgrate","animation","sk_oLegendGhosts_upgrate")
	if self.upgradeSpine then
        self.ui.m_upgradeSpine:addChild(self.upgradeSpine)
        self.upgradeSpine:registerSpineEventHandler(function(event) 
            self.ui.m_upgradeSpine:setVisible(false)
        end, spEventType.SP_ANIMATION_COMPLETE)
        self.ui.m_upgradeSpine:setVisible(false)
	end
end

function OLegendGhostsUpgradeView:initButton(index)
    for index = 1, 4 do
        self.ui["m_pSpriteSelet" .. index]:setVisible(false)
    end

    self:changeSelect(index)
end

function OLegendGhostsUpgradeView:registerTouch()
    local function touchHandle(eventType, x, y)
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            return self:onTouchMoved(x, y)
        else
            return self:onTouchEnded(x, y)
        end
    end
    self:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)
end

function OLegendGhostsUpgradeView:onButtonClose()
    self:call("closeSelf")
end

function OLegendGhostsUpgradeView:refreshView(isPlay)
    self.data = OL_GhostsContoller.buildData[tostring(self.currSelectIndex)]
    self.ui.m_pNodeBuild:removeAllChildren()

    local img = CCLoadSprite:call("createSprite", self.data.baseData.lv_icon..".png")
    local scale = self.currSelectIndex == OL_GhostsContoller.BuildType.Wall and 0.4 or 1
    img:setScale(scale)
    local aplha = tonumber(self.data.baseData.level) == 0 and 150 or 255
    img:setOpacity(aplha)
    self.ui.m_pNodeBuild:addChild(img)

    if isPlay and self.upgradeSpine then
        self.ui.m_upgradeSpine:setVisible(true)
        self.upgradeSpine:setAnimation(0, "animation", false)
    end

    self.ui.m_pLabelName:setString(getLang(self.data.baseData.name))
    self.ui.m_levelText:setString(getLang(52903833, self.data.baseData.level))
    self.ui.m_pNodeList:setVisible(true)
    self.ui.m_pMaxNode:setVisible(false)
    self:setTopBuildImage()
    self:refreshCostView()
end
function OLegendGhostsUpgradeView:isFix()
    local isWall = self.currSelectIndex == OL_GhostsContoller.BuildType.Wall
    if not isWall then
        return false
    end

    local isFix = tonumber(OL_GhostsContoller.wallDef) < tonumber(self.data.baseData.attribute)

    return isFix and isWall
    -- return true
end
function OLegendGhostsUpgradeView:refreshCostView()
    self.ui.m_pControlUse:setEnabled(true)
    self.itemArray = {}
    self.ui.m_pLabelDes:setString("")
    if self:isFix() then
        self.ui.m_pNodeFix:setVisible(true)
        self.ui.m_infoNode_1:setVisible(false)
        self.ui.m_infoNode_2:setVisible(false)
        self.ui.m_pLabelDes:setString(getLang(self.data.baseData.des))
        self.ui.m_pLabelUse:setString(getLang("115334"))

        self.ui.m_pLabelPro:setString(getLang("155002", OL_GhostsContoller.wallDef, self.data.baseData.attribute))

        local scale = tonumber(OL_GhostsContoller.wallDef) / tonumber(self.data.baseData.attribute)

        self.ui.m_pScaleProbar:setScaleX(scale)

        local isCanFix = true
        for _, v in ipairs(self.ghostsConfig.fixItems) do
            local item = OLegendItemController:getInstance():getItemModle():getItemById(v.itemId)
            local tmpUseCount =
                math.ceil((tonumber(self.data.baseData.attribute) - tonumber(OL_GhostsContoller.wallDef)) * v.count)
            local currCount = (item) and tonumber(item.info.count) or 0

            table.insert(self.itemArray, {itemId = v.itemId, count = currCount, useCount = tmpUseCount})
            isCanFix = isCanFix and (currCount >= tmpUseCount)
        end

        self.ui.m_pControlUse:setEnabled(isCanFix)
    else
        
        self.ui.m_pNodeFix:setVisible(false)
        self.ui.m_infoNode_1:setVisible(true)
        self.ui.m_infoNode_2:setVisible(true)
        self.ui.m_pLabelUse:setString(getLang("102104"))
        -- 城墙最大等级比建筑大1
        local maxLevel = self.currSelectIndex == OL_GhostsContoller.BuildType.Wall and self.ghostsConfig.buildingMax or self.ghostsConfig.buildingMax - 1
        if tonumber(self.data.baseData.level) >= maxLevel then
            self:showMaxInfo()
            return
        end

        local attribute = self.data.baseData.attribute
         -- 等级从0开始 索引从1开始
        local nextLevel = self.currSelectIndex == OL_GhostsContoller.BuildType.Wall and tonumber(self.data.baseData.level) + 1 or tonumber(self.data.baseData.level) + 2
        local nextData = self.ghostsBuild[tostring(self.currSelectIndex)][nextLevel]
        -- 56057924;0|56057942;0
        self.ui.m_pMaxValue_1:setString("")
        self.ui.m_pMaxValue_2:setString("")
        if attribute and attribute ~= "" then
            self.ui.m_pNodeUp_1:setVisible(true)
            self.ui.m_pLabelDes_1:setString(getLang(self.data.baseData.des))
            self.ui.m_pLabelNow_1:setString(attribute)
            self.ui.m_pLabelNext_1:setString(nextData.attribute)
            self.ui.m_infoNode_2:setVisible(false)
        else
            local arr1 = string.split(self.data.baseData.effect, "|")
            local arr2 = string.split(nextData.effect, "|")
            local arr3 = string.split(self.data.baseData.eft_des, "|")
            for index = 1, 2 do
                info1 = string.split(arr1[index], ";")
                info2 = string.split(arr2[index], ";")
                if index == 1 then
                    if info1[2] ~= info2[2] then
                        self.ui.m_pNodeUp_1:setVisible(true)
                        self.ui.m_pLabelNow_1:setString(info1[2])
                        self.ui.m_pLabelNext_1:setString(info2[2])
                    else
                        self.ui.m_pNodeUp_1:setVisible(false)
                        self.ui.m_pMaxValue_1:setString(info1[2])
                    end
                    self.ui.m_pLabelDes_1:setString(getLang(arr3[1]))
                else
                    if info1[2] ~= info2[2] then
                        self.ui.m_pNodeUp_2:setVisible(true)
                        self.ui.m_pLabelNow_2:setString(info1[2])
                        self.ui.m_pLabelNext_2:setString(info2[2])
                        self.ui.m_pLabelDes_2:setString(getLang(arr3[2]))
                    else
                        self.ui.m_pNodeUp_2:setVisible(false)
                        self.ui.m_pMaxValue_2:setString(info1[2])
                    end
                    self.ui.m_pLabelDes_2:setString(getLang(arr3[2]))
                end 
            end
            if self.data.baseData.level == 0 then
                self.ui.m_pLabelUse:setString(getLang("52903760"))
            end
        end

        local isCanUp = true
        local arr = string.split(self.data.baseData.upgradeCost, "|")
        for _, v in pairs(arr) do
            local upgradeCost = string.split(v, ";")
            local item = OLegendItemController:getInstance():getItemModle():getItemById(upgradeCost[1])
            local tmpUseCount = tonumber(upgradeCost[2])
            local currCount = (item) and tonumber(item.info.count) or 0

            table.insert(self.itemArray, {itemId = upgradeCost[1], count = currCount, useCount = tmpUseCount})
            isCanUp = isCanUp and (currCount >= tmpUseCount)
        end

        self.ui.m_pControlUse:setEnabled(isCanUp)
    end

    self:initTableView()
end

function OLegendGhostsUpgradeView:showMaxInfo()
    self.ui.m_pMaxNode:setVisible(true)
    self.ui.m_pNodeList:setVisible(false)
    self.ui.m_pControlUse:setEnabled(false)
    self.ui.m_pLabelUse:setString(getLang("221094"))
    local isWall = self.currSelectIndex == OL_GhostsContoller.BuildType.Wall
    if isWall then
        self.ui.m_infoNode_1:setVisible(false)
        self.ui.m_infoNode_2:setVisible(false)
        self.ui.m_pNodeFix:setVisible(true)
        self.ui.m_pLabelDes:setString(getLang(self.data.baseData.des))
        self.ui.m_pLabelUse:setString(getLang("115334"))

        self.ui.m_pLabelPro:setString(getLang("155002", OL_GhostsContoller.wallDef, self.data.baseData.attribute))

        local scale = tonumber(OL_GhostsContoller.wallDef) / tonumber(self.data.baseData.attribute)

        self.ui.m_pScaleProbar:setScaleX(scale)
    else
        self.ui.m_infoNode_1:setVisible(true)
        self.ui.m_infoNode_2:setVisible(true)
        self.ui.m_pNodeUp_1:setVisible(false)
        self.ui.m_pNodeUp_2:setVisible(false)

        local level = tonumber(self.data.baseData.level) + 1 
        local data = self.ghostsBuild[tostring(self.currSelectIndex)][level]
        local arr1 = string.split(data.effect, "|")
        local arr2 = string.split(data.eft_des, "|")
        for index = 1, 2 do
            info1 = string.split(arr1[index], ";")
            if index == 1 then
                self.ui.m_pMaxValue_1:setString(info1[2])
                self.ui.m_pLabelDes_1:setString(getLang(arr2[1]))
            else
                self.ui.m_pMaxValue_2:setString(info1[2])
                self.ui.m_pLabelDes_2:setString(getLang(arr2[2]))
            end
        end
    end
    -- body
end

function OLegendGhostsUpgradeView:setTopBuildImage()
    for index = 2, 4 do
        local data = OL_GhostsContoller.buildData[tostring(index)]
        local img = CCLoadSprite:call("loadResource", data.baseData.lv_icon..".png")
        self.ui["m_pSpriteIcon"..index]:setSpriteFrame(img)
    end
end

function OLegendGhostsUpgradeView:changeSelect(selectId)
    if self.currSelectIndex ~= selectId then
        for index = 1, 4 do
            if selectId == index then
                self.ui["m_pNodeButton" .. index]:setPositionY(30)
                self.ui["m_pSpriteSelet" .. index]:setVisible(true)
            else
                self.ui["m_pSpriteSelet" .. index]:setVisible(false)
                self.ui["m_pNodeButton" .. index]:setPositionY(0)
            end
        end
        self.currSelectIndex = selectId
        self:refreshView()
    end
end

function OLegendGhostsUpgradeView:onTouchBegan(x, y)
    --可解锁

    return true
end

function OLegendGhostsUpgradeView:onTouchEnded(x, y)
    if not touchInside(self.ui.m_pLayerTouch, x, y) then
        self:call("closeSelf")
    end
end

function OLegendGhostsUpgradeView:onTouchMoved(x, y)
end

function OLegendGhostsUpgradeView:onEnter()
    gNotifierCenter:listen("outland_mini_ghost_upgradeBuilding", self.refreshView, self)
    gNotifierCenter:listen("outland_mini_ghost_repairWall", self.refreshView, self)
end

function OLegendGhostsUpgradeView:onExit()
    gNotifierCenter:ignore("outland_mini_ghost_upgradeBuilding", self.refreshView, self)
    gNotifierCenter:ignore("outland_mini_ghost_repairWall", self.refreshView, self)
end

function OLegendGhostsUpgradeView:onButtonCrossbow()
    self:changeSelect(OL_GhostsContoller.BuildType.Crossbow)
end

function OLegendGhostsUpgradeView:onButtonTower()
    self:changeSelect(OL_GhostsContoller.BuildType.Tower)
end
function OLegendGhostsUpgradeView:onButtonDrum()
    self:changeSelect(OL_GhostsContoller.BuildType.Drum)
end
function OLegendGhostsUpgradeView:onButtonWall()
    self:changeSelect(OL_GhostsContoller.BuildType.Wall)
end

function OLegendGhostsUpgradeView:initWarTableView()
    if not self.m_tableView then
        self.m_tableView = cc.TableView:create(self.ui.m_pNodeList:getContentSize())
        self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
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

function OLegendGhostsUpgradeView:cellSizeForTable(tab, idx)
    return 100, 98
end

function OLegendGhostsUpgradeView:tableCellAtIndex(tab, idx)
    if idx >= #self.itemArray then
        return
    end

    local luaIndex = idx + 1

    local itemData = self.itemArray[luaIndex]

    local cell = tab:dequeueCell()

    if not cell then
        cell = ConstItemCell:create() --默认为0
    end

    cell:refreshCell(itemData)

    return cell
end

function OLegendGhostsUpgradeView:numberOfCellsInTableView()
    return #self.itemArray
end

function OLegendGhostsUpgradeView:onButtonUse()
    if self:isFix() then
        OL_GhostsContoller:requestRepairWall(self.data.baseData.id)
    else
        OL_GhostsContoller:requestUpgradeBuilding(self.data.baseData.id)
    end
end

---------------------ConstItemCell-----------------------

function ConstItemCell:create()
    local view = ConstItemCell:new()
    utils.getExtendClass("Template_ui"):create(view, "OLegendItemCell.ccbi", 0, nil, true, nil)
    if view:init() then
        return view
    end

    return nil
end

function ConstItemCell:init()
    return true
end

function ConstItemCell:refreshCell(params)
    self.ui.m_pNodeNum:setVisible(true)
    self.ui.m_itemNode:setScale(0.8)
    self.config = params

    self.ui.m_picNode:removeAllChildren()
    local tbl = {itemId = params.itemId, type = 9, num = params.count}
    LibaoCommonFunc.createItemInfoShow(tbl, self.ui.m_picNode, 94, nil, nil, nil, true)
    self.ui.m_numLabel:setString(self.config.count .. "/" .. self.config.useCount)
    if self.config.count >= self.config.useCount then
        self.ui.m_numLabel:setColor(cc.c3b(255, 255, 255))
    else
        self.ui.m_numLabel:setColor(cc.c3b(255, 0, 0))
    end
end

return OLegendGhostsUpgradeView
