local RaceSettingMidCell = Drequire("game.civilization.raceSetting.RaceSettingMidCell")
local cellWidth = 80
local cellDeltaWidth = 80
local buttonTextPosY = 14
local pointDistance = 50
local pointSprTag = 999
RaceSettingView_new = class("RaceSettingView_new", function() return PopupBaseView:call("create") end)
RaceSettingView_new.__index = RaceSettingView_new

---------------------------信息 Start ---------------------------
RaceSettingCmd = class("RaceSettingCmd", LuaCommandBase)
function RaceSettingCmd.create(raceType)
    local ret = RaceSettingCmd.new()
    ret:initWithName("civilization.change")
    ret:putParam("civilization_type", CCInteger:create(raceType))
    return ret
end

function RaceSettingCmd:handleReceive(dict)
    local flag, params = self:parseMsg(dict)
    Dprint("BalanceInputCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    CCSafeNotificationCenter:postNotification("Race_Setting_Refresh",params)
    return true
end
--------------------------- 信息 End ---------------------------

function RaceSettingView_new:create(showType, sel_type)
    local ret = RaceSettingView_new.new()
    Drequire("game.civilization.raceSetting.RaceSettingView_new_ui"):create(ret, 1)
    if ret:initView(showType, sel_type) == false then
      return nil
    end
    return ret
end

function RaceSettingView_new:initView(showType, sel_type)
    CCLoadSprite:call("loadDynamicResourceByName", "race_base")
	CCLoadSprite:call("loadDynamicResourceByName", "race_base2")
    self:registerTouchFuncs()
    self.m_xmlData = CCCommonUtilsForLua:getGroupByKey("civilization")
    if not self.m_xmlData then
        MyPrint("RaceSettingView_new m_xmlData error !")
        return false
    end
    self.m_typeNum = 0
    for k, v in pairs(self.m_xmlData) do
        if v.type == "4" then
            if not CCCommonUtilsForLua:isFunOpenByKey("china_civilization") then
                self.m_xmlData[k] = nil
            end
        elseif v.type == "5" then
            if not CCCommonUtilsForLua:isFunOpenByKey("arab_civilization") then
                self.m_xmlData[k] = nil
            end
        end
    end
    for k,v in pairs(self.m_xmlData) do  
        self.m_typeNum = self.m_typeNum + 1  
    end  
    if self.m_typeNum < 1 then
        MyPrint("RaceSettingView_new m_xmlData error !")
        return
    end
    self.m_showType = showType or 0
    self.m_nowType = sel_type or 1
    self.m_nowData = {}
    self.m_data = {}
    for k, v in pairs(self.m_xmlData) do
        -- if (v.type ~= "4" or CCCommonUtilsForLua:isFunOpenByKey("china_civilization")) then
            v.showType = self.m_showType
            self.m_data[#self.m_data + 1] = v
        -- end
    end
    table.sort(self.m_data, function(a, b)
        return atoi(a.type) < atoi(b.type)
    end)
    --添加unlock
    -- self.m_typeNum = self.m_typeNum + 1
    -- table.insert(self.m_data , {unlock = true})
    if self.m_nowType > #self.m_data then
        self.m_nowType = #self.m_data
    end

    self.m_nowData = self.m_data[self.m_nowType]
    if not self.m_nowData then
        MyPrint("RaceSettingView_new m_xmlData first data error !")
        return false
    end
    
    if self.m_showType == 0 then
        self.ui.m_closeButton:setVisible(true)
    else
        self.ui.m_closeButton:setVisible(false)
    end

    local midSize = self.ui.m_particleNode:getContentSize()
    local partileNode = cc.Node:create()
    self.ui.m_particleNode:addChild(partileNode)
    partileNode:setPosition(cc.p(midSize.width*0.5, midSize.height*0.5))
    self.m_partileNode = partileNode
    self.ui.m_selectLabel:setString(getLang("190055"))
    self.ui.m_titleLabel:setString(getLang("5530066"))

    local itemId = CivilizationController.m_changeNeedItemId
    local iconName = CCCommonUtilsForLua:getPropById(tostring(itemId), "icon")
    local spr = CCLoadSprite:createSprite(iconName .. ".png")
    if spr then
        self.ui.node_toolSpr:addChild(spr)
        CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 37, true)
    end
    self:addDownScrollToNode()

    if CCCommonUtilsForLua:call("checkBeIphoneX") then 
        self.ui.m_belowNode:setPositionY(self.ui.m_belowNode:getPositionY() + Cocos_iPhoneXBottomSpace) 
    end
    return true;
end

function RaceSettingView_new:refreshParticle(  )
    local nowType = 1
    if self.m_nowData.type then
        nowType = atoi(self.m_nowData.type)
    end
    self.m_partileNode:removeAllChildren()
    
    if nowType < 5 then
        local partileTbl = {
            {{300, 0},{320,-250},{330,50},{210, 35}},
            {{635, 1150},{334, 115},{692, 1147},{637, 128}},
            {{320, 586},{320, 594},{791, 880}},{{0,0}}
        }
        local nameTbl = {"zhongshiji", "weijing", "riben", "huaxia"}
        for i, par in pairs(partileTbl[nowType]) do
            if nameTbl[nowType] == "huaxia" then 
                break
            end
            local particle = ParticleController:call("createParticle", nameTbl[nowType]..i)
            particle:setPosition(cc.p(par[1] - 320, par[2] - 568))
            particle:setContentSize(cc.size(9999, 9999))
            self.m_partileNode:addChild(particle)
        end
    end
end

function RaceSettingView_new:addDownScrollToNode()
    local listViewSize = self.ui.m_middleNode:getContentSize()
    if self.m_tableViewList then
        self.m_tableViewList:removeFromParent()
        self.m_tableViewList = nil
    end

    -- local data = self.m_data
    local function createFunc(index)
        local cell = RaceSettingMidCell.new()
        cell:create({
            params = self.m_data[index + 1],
            index = index+1,
            viewSize = listViewSize,
            })
        return cell
    end
    local function refreshFunc(cell, index)
        cell:refresh({
            params = self.m_data[index + 1],
            index = index+1,
            viewSize = listViewSize,
            })
    end
    local function cellMoveEvent(cell, index)
        self.m_curCell = cell
        if self.m_isFirst then
        else
            self.m_nowType = index + 1
            if self.m_nowType < 1 then
                self.m_nowType = self.m_typeNum
            end
            if self.m_nowType > self.m_typeNum then
                self.m_nowType = 1
            end
        end
        self:refreshUI()
    end

    self.m_isFirst = true
    
    self.m_tableViewList = Drequire("game.utility.TableViewCircle").new({
        size        = listViewSize,
        direction   = kCCScrollViewDirectionHorizontal,
        createFunc  = createFunc,
        refreshFunc = refreshFunc,
        cellMoveEvent = cellMoveEvent,
        cellNum     = self.m_typeNum,
        cellSize    = listViewSize,
    })
    if self.m_tableViewList then
        self.m_tableViewList:moveNextCell(self.m_nowType - 1, true)
        self.m_isFirst = false
    end
    self.ui.m_middleNode:addChild(self.m_tableViewList)
    --point
    self:addChangePointTag()
    --refresh
    self:refreshUI()
end

function RaceSettingView_new:getDataBack( tbl )
    local data = dictToLuaTable(tbl)
    if data.success == "1" then
        local nowType = tonumber(self.m_nowData.type) or 1
        CivilizationController:setCivilizationType(nowType)
        CivilizationController:getPrestigeDonateInfo()
        self:refreshUI()
        
        GameController:call("reloadGame")
    end
end

function RaceSettingView_new:refreshUI(  )
    --point
    local pointSpr = self.ui.m_pointNode:getChildByTag(pointSprTag)
    if pointSpr then
        pointSpr:setPositionX(self.ui.m_pointNode:getChildByTag(self.m_nowType):getPositionX())
    end
    --data
    self.m_nowData = self.m_data[self.m_nowType]
    if not self.m_nowData then
        MyPrint("RaceSettingView_new m_xmlData first data error !")
        return
    end
    self:refreshParticle()
    if self.m_nowData.unlock and self.m_nowData.unlock == true then
        self.ui.m_noLabel:setString(getLang("102515"))
        self.ui.m_labelNode:setVisible(true)
        self.ui.m_buyNode:setVisible(false)
        return
    else
        self.ui.m_labelNode:setVisible(false)
        self.ui.m_buyNode:setVisible(true)
    end
    if self.m_nowData.type then
        local curType = CivilizationController:getCivilizationType()
        local nowType = tonumber(self.m_nowData.type) or 1
        --button
        self.ui.m_selectLabel:setString(getLang("190055"))
        if curType == 0 then
            self.ui.node_cost:setVisible(false)
            self.ui.m_selectLabel:setPositionY(self.ui.node_cost:getPositionY())
            self.ui.m_selectLabel:setSystemFontSize(22)
            self.ui.m_buyButton:setEnabled(true)
        elseif curType == nowType then
            self.ui.node_cost:setVisible(false)
            self.ui.m_selectLabel:setPositionY(self.ui.node_cost:getPositionY())
            self.ui.m_selectLabel:setSystemFontSize(22)
            self.ui.m_buyButton:setEnabled(false)
            self.ui.m_selectLabel:setString(getLang("5530085"))
        else
            self.ui.node_cost:setVisible(true)
            self.ui.m_selectLabel:setPositionY(self.ui.node_cost:getPositionY() + buttonTextPosY)
            local itemId = CivilizationController.m_changeNeedItemId
            local itemCount = 0
            local tinfo = ToolController:call("getToolInfoForLua", tonumber(itemId))
            if tinfo then
                itemCount = tinfo:call("getCNT") or 0
            end
            local changeCost =  CC_CMDITOA(itemCount).."/"..CC_CMDITOA(CivilizationController.m_changeNeedItemNum)
            self.ui.m_numLabel:setString(changeCost)
            self.m_hasCurItem = itemCount
            -- if CivilizationController.m_changeNeedItemNum > itemCount then
            --     self.m_buyButton:setEnabled(false)
            -- else
            --     self.m_buyButton:setEnabled(true)
            -- end
            self.ui.m_buyButton:setEnabled(true)
        end
    end
end

function RaceSettingView_new:addChangePointTag(  )
    if self.m_typeNum > 1 then
        self.ui.m_pointNode:removeAllChildren()
        local leftBeginPos = - (self.m_typeNum - 1) / 2 * pointDistance
        for i=1,self.m_typeNum do
            local pointBg = CCLoadSprite:createSprite("icon_yebiao.png")
            self.ui.m_pointNode:addChild(pointBg)
            pointBg:setTag(i)
            pointBg:setPositionX(leftBeginPos + (i - 1) * pointDistance)
        end
        local pointSpr = CCLoadSprite:createSprite("icon_yebiao2.png")
        self.ui.m_pointNode:addChild(pointSpr)
        pointSpr:setTag(pointSprTag)
        pointSpr:setPositionX(self.ui.m_pointNode:getChildByTag(1):getPositionX())
    end
end

function RaceSettingView_new:onRightButtonClick(  )
    if self.m_tableViewList then
        self.m_tableViewList:moveNextCell(self.m_nowType + 1 - 1, false)
    end
end

function RaceSettingView_new:onLeftButtonClick(  )
    if self.m_tableViewList then
        self.m_tableViewList:moveNextCell(self.m_nowType - 1 - 1, false)
    end
end

function RaceSettingView_new:onBuyButtonClick(  )
    local curType = CivilizationController:getCivilizationType()
    local text = ""
    local nowType = tonumber(self.m_nowData.type) or 1
    if curType == 0 then
        text = getLang("5530002", getLang(self.m_nowData.name))
    else
        if curType ~= nowType and self.m_hasCurItem < CivilizationController.m_changeNeedItemNum then
            local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
            local view = ItemGetMethodView:create(tonumber(CivilizationController.m_changeNeedItemId))
            if view then
                PopupViewController:call("addPopupView", view)
            else
                local name = CCCommonUtilsForLua:getPropById(tostring(CivilizationController.m_changeNeedItemId), "name")
                local text = getLang("5530030", getLang(name))
                local dia = YesNoDialog:call("show", text)
            end
            return
        end
        local value = CivilizationController.m_changePercent - CCCommonUtilsForLua:call("getEffectValueByNum",2284) or 0
        if value < 0 then
            value = 0
        end
        text = getLang("5530003", value, getLang(self.m_nowData.name))
        --2284：切换文明消耗声望降低
    end
    -- 5530027=您将选择{0}作为您的新文明，确认选择该文明？
    -- 5530028=切换文明会降低{0}%当前文明声望（不会降低声望等级）。您将选择{1}作为您的新文明，确认选择该文明？
    if nowType == 1 or IFDDNodeBase:call("IsDownOk", "race_"..(nowType - 1)) then
        if curType == 0 then
            text = getLang("5530027", getLang(self.m_nowData.name))
        else
            local value = CivilizationController.m_changePercent - CCCommonUtilsForLua:call("getEffectValueByNum",2284) or 0
            if value < 0 then
                value = 0
            end
            text = getLang("5530028", value, getLang(self.m_nowData.name))
            --2284：切换文明消耗声望降低
        end
    end
    local function confirmFunc()
        self.ui.m_buyButton:setEnabled(false)
        local cmd = RaceSettingCmd.create(nowType)
        cmd:send()
    end
    local dia = YesNoDialog:call("show", text, cc.CallFunc:create(confirmFunc))
    dia:call("showCancelButton")
end

function RaceSettingView_new:onEnter()
    self:call("setTouchEnabled",true)
    registerScriptObserver(self, self.getDataBack, "Race_Setting_Refresh")
    registerScriptObserver(self, self.refreshUI, PAYMENT_COMMAND_RETURN)
    if self.m_showType ~= 0 then
        CCCommonUtilsForLua:call("setHardExitEnabled" , false)
    end
end

function RaceSettingView_new:onExit()
    self:call("setTouchEnabled",false)
    unregisterScriptObserver(self, "Race_Setting_Refresh")
    unregisterScriptObserver(self, PAYMENT_COMMAND_RETURN)
    if self.m_showType ~= 0 then
        CCCommonUtilsForLua:call("setHardExitEnabled" , true)
    end
end

function RaceSettingView_new:onTouchBegan(x, y)
    self.touch_x = x
    self.touch_y = y
    self.isMoving = -1   -- -1未开始，0开始滑动，1横向，2纵向
    if touchInside(self.ui.m_middleNode, x, y) then
        self.isMoving = 0
        return true
    end
    return false
end

function RaceSettingView_new:onTouchMoved(x, y)
    if self.isMoving == 0 and ccpSquareDistance(cc.p(self.touch_x, self.touch_y), cc.p(x,y)) > 200 then
        local offX = math.abs(self.touch_x - x)
        local offY = math.abs(self.touch_y - y)
        if offX > offY then
            self.isMoving = 1
            self.m_curCell:setTableTouchEnabled(false)
            self.ui.m_buyNode:setVisible(false)
        else
            self.isMoving = 2
            self.m_tableViewList:setTableTouchEnabled(false)
        end
    elseif self.isMoving == 1 then
    elseif self.isMoving == 2 then
    end
end

function RaceSettingView_new:onTouchEnded(x, y)
        if (touchInside(self.ui.m_middleNode, x, y)) then
        end
        if self.isMoving == 1 then
            self.m_curCell:setTableTouchEnabled(true)
        else
            self.m_tableViewList:setTableTouchEnabled(true)
        end
end

function RaceSettingView_new:onCloseButtonClick(  )
    self:call("closeSelf")
end
return RaceSettingView_new