local FavoriteListView = class("FavoriteListView",
    function()
        return PopupBaseView:create()
    end
)
FavoriteListView.__index = FavoriteListView

local OndeItemSelectNotifyKey = "On_DEL_ITEM_SELECT_NOTIFY"

-------------------------- FavoriteCell start ----------------------------
local FavoriteCell = class("FavoriteCell",
    function()
        return cc.Layer:create() 
    end
)

function FavoriteCell:ctor(param)
    local  proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/Lua_FavoriteCell.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        Dprint("Lua_VipStorebuffCell loadccb Lua_GoldAdCommonCell error")
        return false
    end
    self:addChild(nodeccb)
    self.cellData = param.itmeData
    self.selfServerId = param.selfServerId

    local function onTouch(eventType, x, y)
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self:setTouchEnabled(true)
    self:registerScriptTouchHandler(onTouch)
    self:setSwallowsTouches(false)

    self:initData()
    self:setCheckState(param.checkAll)

    return self
end

function FavoriteCell:initData()
    local cellData = self.cellData

    self.m_nameLabel:setString(cellData.name)
    local pos = " X:"..cellData.point.x.." Y:"..cellData.point.y
    if self.selfServerId == cellData.serverId then
        pos = pos.." K:"..cellData.serverId
    end
    self.m_coorLabel:setString(pos)

    self:addpic()

    local newSignKey = "favoriteCell"..cellData.index
    local sign = CCUserDefault:sharedUserDefault():getIntegerForKey(newSignKey, 1)
    self.m_newSprite:setVisible(newSign==1)
end

function FavoriteCell:setCheckState(state)
    if not state then
        state = false
    end
    self.checkState = state
    local cellData = self.cellData
    if state then
        -- 开始删除模拟
        if cellData.selected then
            self.m_select:setVisible(true)
            self.m_unselect:setVisible(false)
        else
            self.m_select:setVisible(false)
            self.m_unselect:setVisible(true)
        end
        self.m_MoveNode:setPositionX(180)
    else
        self.m_select:setVisible(false)
        self.m_unselect:setVisible(false)
        self.m_MoveNode:setPositionX(80)
    end
end

function FavoriteCell:addpic()
    self.m_picNode:removeAllChildren()
    local cellData = self.cellData
    local pic = "orignal_tile_allpic.png";
    local scale = 1.0
    local addX = 0
    local addY = 0

    if cellData.cityType == 1 then -- 城堡
        pic = "quest_BigCastle_icon1.png"
    elseif cellData.cityType == 3 then -- 木粮铁银刚金
        if cellData.resType == 0 then
            pic = "quest_Sawmill_icon1.png"
        elseif cellData.resType == 1 then
            pic = "quest_Mithril Mine_icon1.png"
        elseif cellData.resType == 2 then
            pic = "quest_Iron Mine_icon1.png"
        elseif cellData.resType == 3 then
            pic = "quest_Farm_icon1.png"
        elseif cellData.resType == 4 then
            pic = "quest_Mithril Mine_icon1.png"
        elseif cellData.resType == 5 then
            pic = "0021.png"
            scale = 0.75
            addY = -15.0
        else
            pic = "orignal_tile_allpic.png";
        end
    elseif cellData.cityType == 6 then    --  遗迹
        pic = "quest_Ruins_icon1.png"
        scale = 0.85 
    elseif cellData.cityType == 10 then    -- /王座
        pic = "icon_Allance_head_throne.png"
        scale = 0.7
    elseif cellData.cityType == 12 then    -- /投石机
        pic = "dj_7.png"
        scale = 0.75
        addY = 25
    elseif cellData.cityType == 14 then    -- /联盟堡垒
        pic = "territory_building_lv1.png"
        scale = 0.85
    elseif cellData.cityType == 18 then    -- /联盟资源
        if cellData.resType == 0 then
            pic = "territory_resource_wood.png"
        elseif cellData.resType == 1 then
            pic = "territory_resource_stone.png"
        elseif cellData.resType == 2 then
            pic = "territory_resource_iron.png"
        elseif cellData.resType == 3 then
            pic = "territory_resource_food.png"
        end
    elseif cellData.cityType == 20 then
        pic = "territory_tower0.png"
        scale = 0.75
    elseif cellData.cityType == 21 then -- tile_wareHouse
        pic = "territory_warehouse0.png"
    elseif cellData.cityType == 44 then    -- barbarian
        pic = "barbarian_lv1.png"
        scale = 1.2
    elseif cellData.cityType == KingdomMiracle then   --王国神迹
        pic = "KingdomMiracle_icon.png"
    end
    
    local sprite = CCLoadSprite:call("createSprite", pic)
    if not sprite then
        return
    end
    sprite:setScale(scale)
    self.m_picNode:addChild(sprite)
    sprite:setPosition(cc.p(addX, addY))
end

function FavoriteCell:onUnSelectClick()
    self.cellData.selected = true
    self:setCheckState(true)
    CCSafeNotificationCenter:call("postNotification", OndeItemSelectNotifyKey)
end
function FavoriteCell:onSelectClick()
    -- 已选中，取消选中
    self.cellData.selected = false
    self:setCheckState(true)
    CCSafeNotificationCenter:call("postNotification", OndeItemSelectNotifyKey)
end

-- 点击修改
function FavoriteCell:onEditClick()
    -- body
    local view = AddFavorite:call("create", self.cellData.index, self.cellData.name, self.cellData.type, false)
    PopupViewController:addPopupView(view)
end

function FavoriteCell:onTouchBegan(x, y)
    -- body
    self.touchType = nil
    self.touchX = x
    self.touchY = y
    if not self.checkState and touchInside(self.m_touchNode, x, y) and not touchInside(self.m_infoBtn, x, y) then
        self.touchType = 1
        return true
    end
end
function FavoriteCell:onTouchMoved(x, y)
    if self.touchType then
        if ccpSquareDistance(cc.p(self.touchX, self.touchY), cc.p(x, y)) > 150 then
            self.touchType = nil
        end
    end
end
function FavoriteCell:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.m_touchNode, x, y) then
        -- 点击区域
        local newSignKey = "favoriteCell"..self.cellData.index
        CCUserDefault:sharedUserDefault():setIntegerForKey(newSignKey, 0)
        self.m_newSprite:setVisible(false)

        PopupViewController:call("forceClearAll", true)
        WorldController:call("getInstance"):setProperty("openTargetIndex", self.cellData.index)
        local point = self.cellData.point
        -- scene:call("gotoTilePoint", point)
        local sceneid = SceneController:call("getCurrentSceneId")
        local scene = WorldMapView:call("instance")
        if sceneid == SCENE_ID_WORLD and scene ~= nil then
            -- 跳转
            -- WorldController:call("getInstance"):setProperty("openTargetIndex", sef.cellData.index)
            scene:call("gotoTilePoint", point)
        else
            SceneController:call("gotoScene", SCENE_ID_WORLD, false, true, self.cellData.index)
        end
    end
end
-------------------------- FavoriteCell Ended ----------------------------
-------------------------- FavoriteGroup start ----------------------------
local FavoriteGroupSize = cc.size(640, 60)
local FavoriteCellSize = 170
local FavoriteGroup = class("FavoriteGroup",
    function()
        return CCTableViewCell:new() 
    end
)
FavoriteGroup.__index = FavoriteGroup

function FavoriteGroup:create(param)
    local  proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/Lua_FavoriteGroup.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        Dprint("Lua_VipStorebuffCell loadccb Lua_GoldAdCommonCell error")
        return false
    end
    self:addChild(nodeccb)
    self.nodeccb = nodeccb

    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self.m_touchlayer:setTouchEnabled(true)
    self.m_touchlayer:registerScriptTouchHandler(onTouch)
    self.m_touchlayer:setSwallowsTouches(false)
    registerNodeEventHandler(self)

    self.touchOpen = param.touchOpen

    self.selfServerId = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("selfServerId")
    self:refresh(param)
    return self
end

function FavoriteGroup:refresh(param)
    self.checkAll = param.checkAll
    self.itemData = param.itemData
    local itemData = param.itemData
    local nameList = {"108505", "108506","108520","104738"}
    self.m_titleLabel:setString(getLang(nameList[itemData.index]))

    self.m_floorLabel:setString(""..#itemData.dataList)
    self.m_listNode:removeAllChildren()
    self.cellList = {}
    if itemData.openState and #itemData.dataList > 0 then
        self.m_downNode:setVisible(true)
        -- 展开状态
        local height = FavoriteCellSize * #itemData.dataList
        self.m_left9sprite:setContentSize(cc.size(320, height + 8))
        self.m_right9sprite:setContentSize(cc.size(320, height + 8))

        self.nodeccb:setPositionY(FavoriteGroupSize.height + height)
        local height = 0

        for index, cellData in pairs(itemData.dataList) do
            local cell = FavoriteCell.new({
                itmeData = cellData,
                selfServerId = self.selfServerId,
                checkAll = self.checkAll
                })
            self.m_listNode:addChild(cell)
            height = height + FavoriteCellSize
            cell:setPositionY(0 - height + 5)
            self.cellList[index] = cell
        end

        self.m_jiantouSpr:setRotation(90)
    else
        self.m_downNode:setVisible(false)
        if itemData.openState then
            self.m_jiantouSpr:setRotation(90)
        else
            self.m_jiantouSpr:setRotation(0)
        end
        -- self.nodeccb:setContentSize(FavoriteGroupSize)
        self.nodeccb:setPositionY(FavoriteGroupSize.height)
    end
end

function FavoriteGroup:onTouchBegan(x, y)
    self.touchType = nil
    self.touchX = x
    self.touchY = y
    if touchInside(self.m_myTouchNode, x, y) then
        self.touchType = 100
        return true
    else
        -- local index = self:touchItemCell(x, y)
        -- if index then
        --     self.touchType = index
        --     return true
        -- end
    end
end

function FavoriteGroup:onTouchMoved(x, y)
    if self.touchType then
        if ccpSquareDistance(cc.p(self.touchX, self.touchY), cc.p(x, y)) > 150 then
            self.touchType = nil
        end
    end
end

function FavoriteGroup:onTouchEnded(x, y)
    if self.touchType == 100 and touchInside(self.m_myTouchNode, x, y) then
        -- self.itemData.openState = not self.itemData.openState
        self.touchOpen(self.itemData.index)
    end
end

function FavoriteGroup:onEnter()
    registerScriptObserver(self, self.getCheckState, FavoriteListController.MSG_CHECK_BTN_CHANGE)

end
function FavoriteGroup:onExit()
    unregisterScriptObserver(self, FavoriteListController.MSG_CHECK_BTN_CHANGE)
end

function FavoriteGroup:getCheckState(ref)
    local check = ref:getValue()
    self.checkState = check
    for _, cell in pairs(self.cellList) do
        cell:setCheckState(check)
    end
end

function FavoriteGroup:setModifyState()

end
-------------------------- FavoriteGroup ended ----------------------------

function FavoriteListView:create()
	local view = FavoriteListView.new()
	if view:initView() == false then
		return nil
	end
  	return view
end

function FavoriteListView:initView()
    if self:init(true, 1) == false then
		dump("FavoriteListView init error")
    	return false
	end
    
	self:setHDPanelFlag(true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 6, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 7, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 9, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 101, true)
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 504, true)

    local  proxy = cc.CCBProxy:create()
    local ccbiURL = ""
    ccbiURL = "ccbi/Lua_FavoriteList.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        Dprint("FavoriteListView loadccb Lua_GoldAdCommonCell error")
        return false
    end
    local realSize = cc.Director:getInstance():getIFWinSize()
    self:setContentSize(realSize)
    self:addChild(nodeccb)

	self.m_bIsPad = CCCommonUtilsForLua:isIosAndroidPad()
    registerNodeEventHandler(self)

    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else
            return self:onTouchEnded(x, y)  
        end
    end
    self.m_touchlayer:setTouchEnabled(true)
    self.m_touchlayer:registerScriptTouchHandler(onTouch)
    self.m_touchlayer:setSwallowsTouches(true)

    if self.m_bIsPad then
        nodeccb:setScale(2.4)
        nodeccb:setPosition((realSize.width-640)*0.5, (realSize.height-852)*0.5)
        realSize.width = realSize.width/2.4
        realSize.height = realSize.height/2.4
    else
        local extH = self:getExtendHeight()
        nodeccb:setPositionY(extH)
        self.m_bottomNode:setPositionY(0 - extH)
        local listSize = self.m_listNode:getContentSize()
        self.m_listNode:setContentSize(cc.size(listSize.width, listSize.height + extH))
    end

    self.listViewSize = self.m_listNode:getContentSize()
    addWrapSprite(self.m_wallBgNode, "Mail_diban.png", realSize.height)
    self.m_titleTxt:setString(getLang("108521"))
    self.m_bottomNode:setVisible(false)
    self.m_checkokbtn:setVisible(false)

    self.m_checkall = false
    self.bottomHeight = self.m_bottomNode:getContentSize().height
    FavoriteListController.getInfo()
    return true
end

function FavoriteListView:onEnter()
    registerScriptObserver(self, self.getDataBack, FavoriteListController.MSG_WORLD_FAVO_GET)  -- 获取数据更新
    registerScriptObserver(self, self.onUpdateDelItem, OndeItemSelectNotifyKey)   --点击选中删除数据通知
end

function FavoriteListView:onExit()
    unregisterScriptObserver(self, FavoriteListController.MSG_WORLD_FAVO_GET)
    unregisterScriptObserver(self, OndeItemSelectNotifyKey)  
    CCUserDefault:sharedUserDefault():setIntegerForKey("Favor_open_num", self.openIndex - 1);
end

function FavoriteListView:getDataBack()
    -- body
    local list = FavoriteListController.getFavoriteList()
    local group = {{},{},{},{},}
    for i =1, 4 do
        group[i] = {openState = false, index = i, dataList = {}}
    end
    for _, favorite in pairs(list) do
        if group[favorite.type + 1] then
            local tmp = group[favorite.type+1].dataList
            favorite.selected = false   -- 是否选中
            tmp[#tmp + 1] = favorite
            group[favorite.type+1].dataList = tmp
        end
    end

    -- dump(group, "FavoriteListView:getDataBack() self.groupList is: ", 10)
    for i = 1, 4 do
        table.sort(group[i].dataList, function (a, b)
            return a.createTime > b.createTime
        end)
    end

    self.groupList = group
    self:setOpenNum()
    self:initData()
end

function FavoriteListView:setOpenNum(openNum, stateChanged)
    if not openNum then
        openNum = CCUserDefault:sharedUserDefault():getIntegerForKey("Favor_open_num", 0)
        openNum = openNum + 1
    end
    if openNum < 1 then
        openNum = 1
    end
    self.openIndex = openNum
    -- dump(openNum, " openNum is: ")
    for i =1, 4 do
        if i == openNum then
            if stateChanged then
                self.groupList[openNum].openState = not self.groupList[openNum].openState
            else
                self.groupList[openNum].openState = true
            end
        else
            self.groupList[i].openState = false
        end
        self.groupList[i].check = false
    end
end

function FavoriteListView:update()
	-- self:onTimer()
end

function FavoriteListView:initData()
    local viewSize = self.listViewSize
    if self.m_checkall then
        viewSize = cc.size(self.listViewSize.width, self.listViewSize.height - self.bottomHeight)
    end

    if self.m_dataListView then
        self.m_dataListView:setViewSize(viewSize)
        self.m_dataListView:reloadData()
    else
        local function createFunc(index)
            local item = FavoriteGroup.new()
            return item:create({
                itemData = self.groupList[index + 1],
                checkAll = self.m_checkall,
                touchOpen = function (cellIndex)
                    self:setOpenNum(cellIndex, true)
                    self.m_dataListView:reloadData()
                end,
            })
        end

        local function refreshFunc(cell, index)
            cell:refresh({
                itemData = self.groupList[index + 1],
                checkAll = self.m_checkall,
                })
        end

        local function _numFunc()
            return #self.groupList
        end
        local function _cellSizeFunc(view, index)
            local group = self.groupList[index + 1]
            if group.openState then
                return cc.size(FavoriteGroupSize.width, FavoriteGroupSize.height + FavoriteCellSize * #group.dataList)
            else
                return FavoriteGroupSize
            end
        end

        self.m_dataListView = require("game.utility.TableViewExt").new({
            size        = viewSize,
            direction   = kCCScrollViewDirectionVertical,
            createFunc  = createFunc,
            refreshFunc = refreshFunc,
            numFunc     = _numFunc,
            cellSizeFunc = _cellSizeFunc,
            cellSize    = FavoriteGroupSize,
        })

        self.m_listNode:addChild(self.m_dataListView)
    end
end

function FavoriteListView:onTouchBegan(x, y)
    return true
end

function FavoriteListView:onTouchMoved(x, y)
end

function FavoriteListView:onTouchEnded(x, y)
end


function FavoriteListView:setGroupCellSeleced(selected)
    for _, group in pairs(self.groupList) do
        for key, cell in pairs(group.dataList) do
            cell.selected = selected
        end
    end
    CCSafeNotificationCenter:call("postNotification", FavoriteListController.MSG_CHECK_BTN_CHANGE, CCBool:create(self.m_checkall))
end
-- 下方按钮
function FavoriteListView:onSelectClick()
    -- 全取消
    self.m_select:setVisible(false)
    self.m_unselect:setVisible(true)
    self:setGroupCellSeleced(false)
    self:onUpdateDelItem()
end

function FavoriteListView:onUnSelectClick()
    -- 全选中
    self.m_select:setVisible(true)
    self.m_unselect:setVisible(false)
    self:setGroupCellSeleced(true)
    self:onUpdateDelItem()
end
-- 删除收藏点
function FavoriteListView:onDelOpration()
    if self.m_checkall then
        local hasSelect = false
        for _, group in pairs(self.groupList) do
            for key, cell in pairs(group.dataList) do
                if cell.selected then
                    local function delCallBack()
                        self:delFavoerite()
                    end
                    YesNoDialog:show(getLang("108526"), delCallBack)
                    return
                end
            end
        end
        if not hasSelect then
            CCCommonUtilsForLua:flyHint("", "", getLang("108906"));
        end
    end
end

function FavoriteListView:delFavoerite()
    -- index;sererId
    -- 228372;1|292046;1|665936;1
    -- local str = nil
    local p = CCArray:create()
    local d = CCArray:create()
    for _, group in pairs(self.groupList) do
        for key, cell in pairs(group.dataList) do
            if cell.selected then
                -- if str then
                --     str = str .."|".. cell.index..";"..cell.serverId
                -- else
                --     str = cell.index..";"..cell.serverId
                -- end
                p:addObject(CCInteger:create(cell.index))
                d:addObject(CCInteger:create(cell.serverId))
            end
        end
    end
    -- dump(str, " delFavoerite ~~~~")
    FavoriteListController.delItems(p, d)

end

function FavoriteListView:onUpdateDelItem()
    local num = 0
    for _, group in pairs(self.groupList) do
        for key, cell in pairs(group.dataList) do
            if cell.selected then
                num = num + 1
            end
        end
    end

    if num == 0 then
        self.m_select:setVisible(false)
        self.m_unselect:setVisible(true)
    end

    self.m_delNum:setString("(".. tostring(num)..")")
end


-- 右上按钮
function FavoriteListView:onCheckOK()
    -- 恢复正常界面
    self.m_checkbtn:setVisible(true)
    self.m_checkokbtn:setVisible(false)
    self.m_bottomNode:setVisible(false)
    self.m_checkall = false
    self:setGroupCellSeleced(false)
    if self.m_dataListView then
        self.m_dataListView:setPositionY(0)
        self.m_dataListView:setViewSize(self.listViewSize)
        self.m_dataListView:reloadData()
    end
end

function FavoriteListView:onCheckBtnOccor()
    -- 进入有选中界面，用于删除
    self.m_checkbtn:setVisible(false)
    self.m_checkokbtn:setVisible(true)
    self.m_bottomNode:setVisible(true)
    self.m_checkall = true
    self:setGroupCellSeleced(false)
    self:onUpdateDelItem()
    -- self.m_select:setVisible(false)
    -- self.m_unselect:setVisible(true)
    if self.m_dataListView then
        self.m_dataListView:setPositionY(self.bottomHeight)

        local viewSize = cc.size(self.listViewSize.width, self.listViewSize.height - self.bottomHeight)
        self.m_dataListView:setViewSize(viewSize)
        self.m_dataListView:reloadData()
    end
end

return FavoriteListView

