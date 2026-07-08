
local CC_ITOA = tostring

--class
local MainCityView = class("MainCityView", function ()
        return PopupBaseView:create()
    end)

local RevengeListItem = class("RevengeListItem", function ()
        return cc.TableViewCell:create()
    end)

MainCityView.m_scrollView = nil --CCScrollView
MainCityView.m_buildId = 0 --int

function MainCityView:create(param) --int(buildingId)
    local view = MainCityView.new()
    Drequire("game.city.MainCityView_ui"):create(view, 0)
    if view:initView(param) == false then
        return nil
    end
    return view
end

function MainCityView:ctor ()
    self.m_tableViewTask = nil
    self.curSel = 1
    self.m_tableView = nil

    self.ctlRevenge = Drequire('game.city.RevengeListController')
end

function MainCityView:initView(param) --int
    -- self:init(true, 0)
    
    if (param == nil) then
        return false
    end

    self.m_buildId = param

    local m_info = FunBuildController:call("getInstance"):call("getFunbuildForLua", self.m_buildId) --FunBuildInfo
    if m_info == nil then
        return false
    end
    local m_info_name = m_info:getProperty("name")
    local m_info_level = m_info:getProperty("level")
    local m_info_starNum = m_info:getProperty("starNum")
    local m_info_type = m_info:getProperty("type")
    local fbc_building_Miracle_open = FunBuildController:call("getInstance"):getProperty("building_Miracle_open")

    local title = _lang(m_info_name) .. " " .. _lang_1("102272", CC_ITOA(m_info_level))     --102272=等级{0}
    if (FunBuildController:call("getInstance"):call("checkOpenUpstar", m_info_type) and fbc_building_Miracle_open ~= 0) then
        if (m_info_starNum >= 1) then
            title = _lang(m_info_name) .. " " .. _lang("160001") .. " " .. CC_ITOA(m_info_starNum)  --160001=荣耀
        end
    end

    MyPrint('MainCityView:initView() title=', title)
    self:setTitleName(title)
    self.isShowRes = true  -- CCCommonUtilsForLua:isFunOpenByKey('resource_buff_UI_opt')
    CCCommonUtilsForLua:call('setButtonTitle', self.ui.m_tabButton1, _lang('4510004'))  --4510004=资源概况
    if CCCommonUtilsForLua:isFunOpenByKey('civilization_fortress_extend') and self.m_buildId >= 820000100 then
        self.ui.m_tabButton1:setPositionX(0)
        self.ui.m_tabButton1:setContentSize(cc.size(self.ui.m_tabButton1:getContentSize().width * 2, self.ui.m_tabButton1:getContentSize().height))
        self.ui.m_tabButton1:setPreferredSize(self.ui.m_tabButton1:getContentSize())

        self.ui.m_tabButton2:setVisible(false)
        self.ui.m_sprDivLine:setVisible(false)

        self:updateResInfoForCiv()
    elseif CCCommonUtilsForLua:isFunOpenByKey('resource_buff_UI_opt') then -- 只显示对立榜
        self:setTitleName(_lang('4510000'))
        self.ui.m_topImgNode:setPositionY(self.ui.m_topImgNode:getPositionY() + 60)
        self.ui.m_topTabNode:setVisible(false)
        self.isShowRes = false
        self:onTabButton2Click()
    else
        CCCommonUtilsForLua:call('setButtonTitle', self.ui.m_tabButton2, _lang('4510000'))  --4510000=仇人榜
        
        for i=4510000,4510004 do
            MyPrint(tostring(i), _lang(tostring(i)))
        end
        
        -- local addHeight = self:call("getExtendHeight")
        -- local oldWidth = self.ui.m_infoList:getContentSize().width
        -- local oldHeight = self.ui.m_infoList:getContentSize().height
        -- self.ui.m_infoList:setPositionY(self.ui.m_infoList:getPositionY() - addHeight)
        -- self.ui.m_infoList:setContentSize(cc.size(oldWidth, oldHeight + addHeight))
        
        self:updateResInfo()
    end

    return true
end

function MainCityView:onEnter ()
    MyPrint('MainCityView:onEnter',self.curSel)
    local function onRevengeListRefresh (params)
        local rawData = dictToLuaTable(params)
        dump(rawData, 'MainCityView onRevengeListRefresh')
        self.ctlRevenge:refreshFromData(rawData)
        if 2 == self.curSel then
            self:refreshRevengeInfo()
        end
    end
    local handler = self:registerHandler(onRevengeListRefresh)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "RevengeList.refresh")

    if 2 == self.curSel then
        self.ui.m_infoList:removeAllChildren()
        -- 刷新列表
        self:updateRevengeInfo()
    end

end

function MainCityView:onExit ()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "RevengeList.refresh")
end

function MainCityView:updateResInfo ()
    self.m_scrollView = cc.ScrollView:create(self.ui.m_infoList:getContentSize())
    self.m_scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.ui.m_infoList:addChild(self.m_scrollView)
    
    local _itemH = 145
    local curY = 0
    local curX = 0
    
    -- //  -1表示兵力 0表示木头，1表示石头，2表示铁，3表示粮食
    local m_tmpType = {} --vec<int>
    m_tmpType[1] = WorldResourceType.Wood
    m_tmpType[2] = WorldResourceType.Food
    m_tmpType[3] = WorldResourceType.Iron
    m_tmpType[4] = WorldResourceType.Stone
    
    local mlv = FunBuildController:call("getInstance"):call("getMainCityLv") --int
    local bbk4 = FunBuildController:call("getInstance"):getProperty("building_base_k4")
    local bbk3 = FunBuildController:call("getInstance"):getProperty("building_base_k3")
    for i = #m_tmpType, 1, -1 do
        local canSt = true
        local curType = m_tmpType[i]
        if (curType==WorldResourceType.Stone) then
            if  mlv < bbk4 then
                canSt = false
            end
        end

        if (curType==WorldResourceType.Iron) then
            if mlv < bbk3 then
                canSt = false
            end
        end

        if true or canSt then --c里就是这么写的咯
            local ResInfoCell = Drequire("game.city.ResInfoCell_Lua")
            local cell = ResInfoCell:create(curType, self.m_buildId)
            cell:setPosition(cc.p(curX, curY))
            cell:setTouchNode(self.ui.m_infoList)
            curY = curY + _itemH
            self.m_scrollView:addChild(cell)
        end
    end
    
    if curY <= self.ui.m_infoList:getContentSize().height then
        self.m_scrollView:setTouchEnabled(false)
    end
    self.m_scrollView:setContentSize(cc.size(self.ui.m_infoList:getContentSize().width, curY));
    self.m_scrollView:setContentOffset(cc.p(0, self.ui.m_infoList:getContentSize().height - curY))
end

--【Awen】文明堡垒更新资源信息
function MainCityView:updateResInfoForCiv(  )
    Dprint("MainCityView:updateResInfoForCiv")
    self.m_scrollView = cc.ScrollView:create(self.ui.m_infoList:getContentSize())
    self.m_scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.ui.m_infoList:addChild(self.m_scrollView)
    
    local _itemH = 145
    local curY = 0
    local curX = 0

    local _tmpType = {}
    _tmpType[1] = WorldResourceType.CivIron
    _tmpType[2] = WorldResourceType.CivStone
    _tmpType[3] = WorldResourceType.CivCrystal
    for i=1,#_tmpType do
        local ResInfoCell = Drequire("game.city.ResInfoCell_Lua")
        local cell = ResInfoCell:create(_tmpType[i], self.m_buildId)
        cell:setPosition(cc.p(curX, curY))
        cell:setTouchNode(self.ui.m_infoList)
        curY = curY + _itemH
        self.m_scrollView:addChild(cell)
    end
    
    if curY <= self.ui.m_infoList:getContentSize().height then
        self.m_scrollView:setTouchEnabled(false)
    end
    self.m_scrollView:setContentSize(cc.size(self.ui.m_infoList:getContentSize().width, curY));
    self.m_scrollView:setContentOffset(cc.p(0, self.ui.m_infoList:getContentSize().height - curY))
end

function MainCityView:updateRevengeInfo ()
    self.ctlRevenge:requestData()
end

function MainCityView:refreshRevengeInfo ()
    self.revengeList = self.ctlRevenge.dataArr
    dump(self.revengeList, 'MainCityView:refreshRevengeInfo')
    if #self.revengeList > 0 then
        self.ui.m_tipsLabel:setVisible(false)
    else
        self.ui.m_tipsLabel:setVisible(true)
    end

    local function numberOfGridsInCell (tab)
        return 1
    end
    local fixY = self.isShowRes and 0 or 60
    -- local delegate = {}
    -- delegate.gridAtIndex = function(tab, idx) return self:tableCellAtIndexRevenge(tab, idx) end
    -- delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableViewRevenge(tab) end
    -- delegate.numberOfGridsInCell = numberOfGridsInCell
    -- delegate.gridSizeForTable = function(tab, idx) return self:cellSizeForTableRevenge(tab, idx) end
    -- delegate.tableCellTouched = function(tab, cell) return self:tableCellTouchedRevenge(tab, cell) end
   
    self.m_tableView = cc.TableView:create(self.ui.m_infoList:getContentSize())
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:setDelegate()
    self.m_tableView:registerScriptHandler(function(tab, cell) self:tableCellTouchedRevenge(tab, cell) end, cc.TABLECELL_TOUCHED)
    self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTableRevenge(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndexRevenge(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
    self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableViewRevenge(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    
    self.m_tableView:setSwallowsTouches(true)
    self.ui.m_infoList:addChild(self.m_tableView)
    self.m_tableView:setPosition(cc.p(0, fixY))
    self.m_tableView:setAnchorPoint(cc.p(0,0))

    self.m_tableView:reloadData()
end

--tabview revenge
function MainCityView:cellSizeForTableRevenge (view, idx)
    if idx == nil then
        return 0,0
    end
    return 640, 150
end

function MainCityView:tableCellAtIndexRevenge (view, idx)
    MyPrint("MainCityView:tableCellAtIndexRevenge", idx)
    idx = idx + 1
    local arr = self.revengeList
    if idx > #arr then
        MyPrint("XYLUA: LenError",idx, #arr)
        return nil
    end
    
    local cell = view:dequeueCell()
    if cell ~= nil then
        cell:setData(arr[idx])
    else
        cell = RevengeListItem.create(arr[idx])
    end

    return cell
end

function MainCityView:numberOfCellsInTableViewRevenge (view)
    if not self.revengeList then
        return 0
    end
    return #self.revengeList
end

function MainCityView:tableCellTouchedRevenge (view, cell)
    MyPrint('MainCityView:tableCellTouchedRevenge')

    local dict = CCDictionary:create()
    dict:setObject(CCString:create("GeneralsPopupView"), "name")
    dict:setObject(CCString:create(cell.data.uid), "uid")
    LuaController:call("openPopViewInLua", dict)

    Drequire("game.city.RevengeListCmd")("update", cell.data):send()
end

function MainCityView:onTabButton1Click ()
    self.ui.m_infoList:removeAllChildren()
    self.curSel = 1
    self:updateResInfo()
    self.ui.m_tabButton1:setEnabled(false)
    self.ui.m_tabButton2:setEnabled(true)
    self.ui.m_tipsLabel:setVisible(false)
end

function MainCityView:onTabButton2Click ()
    if FunOpenController:isUnlock("fun_enemyList", true) then
        self.ui.m_infoList:removeAllChildren()
        self.curSel = 2
        self:updateRevengeInfo()
        self.ui.m_tabButton1:setEnabled(true)
        self.ui.m_tabButton2:setEnabled(false)
    end
end

function MainCityView:onTouchBegan (x, y)
    MyPrint('MainCityView:onTouchBegan')

end

function MainCityView:onTouchEnded (x, y)
    MyPrint('MainCityView:onTouchEnded')
    self:call('closeSelf')
end

------------------------------------------

function RevengeListItem.create (taskData)
    local view = RevengeListItem.new()
    Drequire("game.city.RevengeRankCell_ui"):create(view, 0)
    if view:initView(taskData) then
        return view
    end
    return nil
end

function RevengeListItem:ctor ()
    MyPrint("RevengeListItem taskId", self.taskId)

    local tlayer = cc.Layer:create()
    self.touchlayer = tlayer
    self.startTouchPt = cc.p(0, 0)
    local function touchHandle (eventType, x, y)
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            
        else
            self:onTouchEnded(x, y)
        end
    end

    self:addChild(tlayer)
    tlayer:setTouchEnabled(true)
    tlayer:setSwallowsTouches(false)
    tlayer:registerScriptTouchHandler(touchHandle)

    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    
    self:registerScriptHandler(onNodeEvent)
end

function RevengeListItem:initView (taskData)
    local function onNodeEvent( event )
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)

    self:setData(taskData)
    return true
end

function RevengeListItem:onEnter ()
    -- MyPrint('RevengeListItem:onEnter')
    self.touchlayer:setSwallowsTouches(false)
end

function RevengeListItem:onExit ()
end

function RevengeListItem:setData (data)
    self.data = data

    self:updateUser()

    if data.hurt > 0 or data.dead > 0 then
        self.ui.m_resSprite1:setSpriteFrame(CCLoadSprite:call("loadResource", "icon-jisha.png"))
        self.ui.m_resSprite1:setScale(1)
        self.ui.m_resLabel1:setString(CC_ITOA_K(data.dead))
        self.ui.m_resSprite2:setSpriteFrame(CCLoadSprite:call("loadResource", "icon-shangbing.png"))
        self.ui.m_resLabel2:setString(CC_ITOA_K(data.hurt))
        self.ui.m_resNode2:setVisible(true)
        self.ui.m_resNode3:setVisible(false)
        self.ui.m_resNode4:setVisible(false)
        self.ui.m_desLabel:setString(_lang('4510002'))
    elseif data.civilizationCrystal > 0 then
        self.ui.m_resSprite1:setSpriteFrame(CCLoadSprite:call("loadResource", "jiejing001.png"))
        self.ui.m_resSprite1:setScale(0.3)
        self.ui.m_resLabel1:setString(CC_ITOA_K(data.civilizationCrystal))
        self.ui.m_resNode2:setVisible(false)
        self.ui.m_resNode3:setVisible(false)
        self.ui.m_resNode4:setVisible(false)
        self.ui.m_desLabel:setString(_lang('4510001'))
    else
        self.ui.m_resSprite1:setSpriteFrame(CCLoadSprite:call("loadResource", "ui_wood.png"))
        self.ui.m_resSprite1:setScale(1)
        self.ui.m_resLabel1:setString(CC_ITOA_K(data.wood))
        self.ui.m_resSprite2:setSpriteFrame(CCLoadSprite:call("loadResource", "ui_food.png"))
        self.ui.m_resLabel2:setString(CC_ITOA_K(data.food))
        self.ui.m_resSprite3:setSpriteFrame(CCLoadSprite:call("loadResource", "ui_iron.png"))
        self.ui.m_resLabel3:setString(CC_ITOA_K(data.iron))
        self.ui.m_resSprite4:setSpriteFrame(CCLoadSprite:call("loadResource", "ui_silver.png"))
        self.ui.m_resLabel4:setString(CC_ITOA_K(data.stone))
        self.ui.m_resNode2:setVisible(true)
        self.ui.m_resNode3:setVisible(true)
        self.ui.m_resNode4:setVisible(true)
        self.ui.m_desLabel:setString(_lang('4510001'))
    end
end

function RevengeListItem:updateUser ()
    local picPath = self.data.pic
    if '' == picPath then
        picPath = 'g044.png'
    else
        picPath = picPath .. '.png'
    end

    local icon = CCLoadSprite:call("createSprite", picPath, CCLoadSpriteType.CCLoadSpriteType_HEAD_ICON)
    CCCommonUtilsForLua:setSpriteMaxSize(icon, 104, true)
    self.ui.m_headNode:addChild(icon)

    local picVer = self.data.picVer
    if (CCCommonUtilsForLua:call('isUseCustomPic', picVer)) then
        self.m_headImgNode = HFHeadImgNode:call('create')

        local uid = self.data.uid
        local picUrl = CCCommonUtilsForLua:call('getCustomPicUrl', uid, picVer)
        self.m_headImgNode:call('initHeadImgUrl2', self.ui.m_headNode, picUrl, 1.0, 104, true)
    end

    self.ui.m_nameLabel:setString(self.data.name)
end

function RevengeListItem:onTouchBegan (x, y)
    --MyPrint("AllianceBossRankView_TopCell:onTouchBegan")
    self.startTouchPt = cc.p(x, y)
    if isTouchInside(self.ui.m_touchNode, x ,y) then
        return true
    end

    return false
end

function RevengeListItem:onTouchEnded (x, y)
    local dis = 10
    if CCCommonUtilsForLua:call("isIosAndroidPad") then
        dis = 20
    end
    if cc.pGetDistance(cc.p(x, y), self.startTouchPt) > dis then
        return
    end
end

return MainCityView


