---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE 背包视图类
---------------------------------------------------------------------------------------------
local fontColor_unselect = cc.c3b(166, 171, 176)
local fontColor_select = cc.c3b(251, 235, 187)
local PVEBagCtl =  require("game.PVE2023.PveBag.PVEBagCtl").getInstance()
local PveBagView = class("PveBagView", cc.Layer)
local NUM_CELLS = 4
local DEFAULT_ROW = 10
local CELL_WIDTH = 150
local CELL_HEIGHT = 120
local POP_INOF_TAG = 99999
local PVE_BAG_SELECT_MODE = {
    NORMAL_MODE = 1,    --正常模式
    DELIVER_MODE = 2,   --任意交付模式 -- 建筑上的功能
}
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function PveBagView:ctor(viewSize)
    CCLoadSprite:call("loadDynamicResourceByName", "PveEquipment_face")
    utils.getExtendClass( "Template_ui" ):create(self,"PveBagView.ccbi",0,viewSize,true,{
        "onClickClose","onClickDeliverGoods"
    })
	self:initView()
    self.lockData = {}
end
---------------------------------------------------------------------------------------------
-- initView -- 初始化视图 
---------------------------------------------------------------------------------------------
function PveBagView:initView()
    PVEBagCtl:reqData()
	local function touchHandle(eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
			self:onTouchMoved(x, y)
        elseif eventType == "ended" then
			self:onTouchEnded(x, y)
		end
	end
	self.ui.m_touchLayer:registerScriptTouchHandler(touchHandle)
	self.ui.m_touchLayer:setTouchEnabled(true)
	self.ui.m_touchLayer:setSwallowsTouches(false)
    self:setSelectMode(PVE_BAG_SELECT_MODE.NORMAL_MODE)
    self.ui.m_titleTxt:setString(getLang('102160'))
    self:setSwitch()
    self:initTableView()
    --self:refreshView()
	return true
end

---------------------------------------------------------------------------------------------
-- setParentIns -- 父类
---------------------------------------------------------------------------------------------
function PveBagView:setParentIns(parentIns)
    self.parentIns = parentIns
end
---------------------------------------------------------------------------------------------
-- onEnter -- 进入视图 
---------------------------------------------------------------------------------------------
function PveBagView:onEnter()
    self:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
    registerScriptObserver(self, self.refreshView, MSG_REFREASH_TOOL_DATA)
    gNotifierCenter:listen("msg_PVEBag_refresh", self.refreshView, self)
    local function keyBackListener(keyCode, event)
        self:onAndroidKeyBack(keyCode, event)
	end
	self.m_listerner = cc.EventListenerKeyboard:create()
    self.m_listerner:registerScriptHandler(keyBackListener, cc.Handler.EVENT_KEYBOARD_RELEASED)
	cc.Director:getInstance():getEventDispatcher():addEventListenerWithSceneGraphPriority(self.m_listerner, self)
end
---------------------------------------------------------------------------------------------
-- onExit -- 离开视图  
---------------------------------------------------------------------------------------------
function PveBagView:onExit()
    unregisterScriptObserver(self, MSG_REFREASH_TOOL_DATA)
    gNotifierCenter:ignore("msg_PVEBag_refresh", self.refreshView, self)
    cc.Director:getInstance():getEventDispatcher():removeEventListener(self.m_listerner)
end
---------------------------------------------------------------------------------------------
-- onCleanup -- 清理视图 
---------------------------------------------------------------------------------------------
function PveBagView:onCleanup()
    ToolController:call("clearNewGoodsList")
    -- gNotifierCenter:ignoreScope(self)
end
---------------------------------------------------------------------------------------------
-- onClickClose -- 点击关闭按钮
---------------------------------------------------------------------------------------------
function PveBagView:onClickClose()
    self:removeFromParent()
end
---------------------------------------------------------------------------------------------
-- refreshView -- 刷新视图
---------------------------------------------------------------------------------------------
function PveBagView:refreshView(param)
    self:tryClearPopInfoLayer()
    self.lockData = PVEBagCtl:getLockData()
    --锁定的背景布局
    local maxLockNum =  self.lockData and tonumber( self.lockData.bagLockLimit) or 0
    --maxLockNum = 2
    local raw = math.ceil(maxLockNum/NUM_CELLS)
    self.ui.m_sprBg:setContentSize(cc.size(600,raw * CELL_HEIGHT +10))
    self.ui.m_nodeLock:setContentSize(cc.size(600,raw * CELL_HEIGHT +10))
    self.ui.m_sprBg:setPositionX(280)
    self.ui.m_nodeLockSpr:setPositionX(280)
    self.ui.m_nodeLock:setVisible(maxLockNum > 0)
    self.lockRaw = raw
    local listData = ToolController:call("getPveDataList")
    if self.m_curIdx ~= 1 then
        listData = table.findAll(listData, function(cur)
            local page = CCCommonUtilsForLua:getPropByIdGroup("goods",tostring(cur),"page")
            local curSelectPage = self.m_curIdx - 1
            return curSelectPage == atoi(page) or ( self.lockData and self.lockData.lockItem and self.lockData.lockItem[tostring(cur)] ==true)
        end)
    end
    local newGoodsList = ToolController:call("getInstance"):getProperty("m_newGoodsList")
    local newGoodsMap = {}
    if not table.isNilOrEmpty(newGoodsList) then
        for _, v in ipairs(newGoodsList) do
            newGoodsMap[v] = v
        end
    end
    self.m_newGoodsMap = newGoodsMap
    table.sort(listData, function(a,b)
       
        local a_info = ToolController:call("getToolInfoForLua", a)
        local b_info = ToolController:call("getToolInfoForLua", b)
        local a_isNew = self.m_newGoodsMap[a] ~= nil and 1 or 0
        local b_isNew = self.m_newGoodsMap[b] ~= nil and 1 or 0
        local a_orderNum = a_info:getProperty("orderNum")
        local b_orderNum = b_info:getProperty("orderNum")
        local a_lock = 0
        local b_lock = 0
        if  self.lockData and  self.lockData.lockItem then
            a_lock =  self.lockData.lockItem[tostring(a)] and 1 or 0
            b_lock =  self.lockData.lockItem[tostring(b)] and 1 or 0
        end
        if  a_lock ~= b_lock then
            return a_lock > b_lock
        elseif a_isNew ~= b_isNew then
            return a_isNew > b_isNew
        else
            return a_orderNum < b_orderNum
        end
    end)
    if maxLockNum > 0 then
        local lockLastNum = 0
        for i=1,#listData do
            if self.lockData and self.lockData.lockItem and self.lockData.lockItem[tostring(listData[i])] then
                lockLastNum = i
            else
                break
            end
        end
        --最大锁定位置不满一行补齐空位，
        local first = math.min(lockLastNum,maxLockNum) 
        for i= first + 1,NUM_CELLS * raw do
            if i <= maxLockNum then
                table.insert(listData,i,-1)
            else
                table.insert(listData,i,0)
            end
        end
    end
    local dataNum = listData and #listData or 0
    local defaultNum = DEFAULT_ROW * NUM_CELLS
    if dataNum < defaultNum then
        for idx = dataNum + 1, defaultNum do
            table.insert(listData, -1)
        end
    end
    self.m_data = listData
    self:refreshTableViewData(param)
    self.ui.m_nodeLock:setPositionY(self.m_tableView:getContentSize().height)
    --背包格子数量
    local isFull,curNum,maxNum = PVEBagCtl:checkBagFull()
    self.ui.m_limitNum:setString(string.join('', curNum, '/', maxNum))
    local color = isFull and cc.c3b(222,0,0) or cc.c3b(255,255,255)
    self.ui.m_limitNum:setColor(color)
end
---------------------------------------------------------------------------------------------
-- refreshTableViewData -- 刷新tableview，记录位移offset
---------------------------------------------------------------------------------------------
function PveBagView:refreshTableViewData(param)
    local offset = self.m_tableView.m_tableView:getContentOffset()
    self.m_tableView:reloadData()
    if not self.m_hadInit then
        self.m_hadInit = true
    else
        if param and param.isToDoLock then
            --上锁 或者 解锁 刷新tableview置顶到锁定区域
            return
        end
        self.m_tableView.m_tableView:setContentOffset(offset)
    end
end
---------------------------------------------------------------------------------------------
-- initTableView -- 初始化装备tableview
---------------------------------------------------------------------------------------------
function PveBagView:initTableView()
	local delegate = {}
    delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

    self.ui.m_listNode:removeAllChildren()
    local size = self.ui.m_listNode:getContentSize()
    self.m_tableView = Drequire("game.utility.TableViewMultiCol").new(size)
    self.m_tableView:setDelegate(delegate)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    -- self.m_tableView.m_tableView:setBounceable(false)
    self.ui.m_listNode:addChild(self.m_tableView)

    local container = self.m_tableView:getContainer()
	self.ui.m_nodeLock:removeFromParent()
    container:addChild(self.ui.m_nodeLock)
end
---------------------------------------------------------------------------------------------
-- gridAtIndex -- 装备tableview中cell数据刷新
---------------------------------------------------------------------------------------------
function PveBagView:gridAtIndex(tab, idx)
    if table.isNilOrEmpty(self.m_data) then
        return
    end
    local luaIdx = idx + 1
    if luaIdx > #self.m_data then return end

    local cell = tab:dequeueGrid()
    if not cell then 
        cell = Drequire("game.PVE2023.PveBag.PveBagCell"):create() 
    end
    local params = {
        parentIns = self,
        itemId = self.m_data[luaIdx],
        isNew = self.m_newGoodsMap[self.m_data[luaIdx]] ~= nil
    } 
    cell:refreshCell(params, idx)
    return cell
end
---------------------------------------------------------------------------------------------
-- numberOfCellsInTableView -- 装备Cell的行数，默认设为10
---------------------------------------------------------------------------------------------
function PveBagView:numberOfCellsInTableView()
    return self.m_data and math.ceil(#self.m_data / NUM_CELLS) or 10
end
---------------------------------------------------------------------------------------------
-- numberOfGridsInCell -- 装备Cell的每行数量
---------------------------------------------------------------------------------------------
function PveBagView:numberOfGridsInCell()
    return NUM_CELLS
end
---------------------------------------------------------------------------------------------
-- gridSizeForTable -- 装备Cell的宽高
---------------------------------------------------------------------------------------------
function PveBagView:gridSizeForTable(tab, idx)
    local height = CELL_HEIGHT
    if idx and self.lockRaw  > 0 and idx + 1 == self.lockRaw + 1 then
        height = CELL_HEIGHT + 20
    end
   return CELL_WIDTH, height
end
---------------------------------------------------------------------------------------------
-- setSwitch -- 设置tab按钮
---------------------------------------------------------------------------------------------
function PveBagView:setSwitch(  )
    self.m_curIdx = 1
	local touchGroup = self.m_touchGroup
	if not touchGroup then
        --全部,资源,钥匙，信息,任务
		local names = {getLang('52631047'), getLang('52631048'),getLang('52631049'),getLang('52631050'),getLang('52631051')}
		local sw = 640
		local bw = sw / #names
        bw = bw > 200 and bw or 200
		
		touchGroup = Drequire("utils.switchBtnGroup").create({
            btn_names=names, 
            size_cfg={sw,62,bw},
            parKey="PveBagView",
            fc_cfg = {fontColor_unselect,20}
        }, handler(self,self.toggleIdx))

        local btns = touchGroup:getBtns()
        for _,btn in ipairs(btns) do
            btn:setBackgroundSpriteForState(CCLoadSprite:call('createScale9Sprite', "EquipPVE_btn_01.png"), CCControlStateNormal)
            btn:setBackgroundSpriteForState(CCLoadSprite:call('createScale9Sprite', "EquipPVE_btn_01.png"), CCControlStateHighlighted)
            btn:setBackgroundSpriteForState(CCLoadSprite:call('createScale9Sprite', "EquipPVE_btn_02.png"), CCControlStateDisabled)
        end

		self.ui.m_switchroot:addChild(touchGroup)
        self.m_touchGroup = touchGroup
        self:setTouchGroupFontColor(self.m_curIdx)
	end
end
---------------------------------------------------------------------------------------------
-- setSwitch -- tab按钮点击回调
---------------------------------------------------------------------------------------------
function PveBagView:toggleIdx( switchIdx )
    self:setTouchGroupFontColor(switchIdx)
	self.m_curIdx = switchIdx
    if self.m_hadInit then
        self.m_hadInit = false
        self:refreshView()
    end
end
function PveBagView:setTouchGroupFontColor( idx )
	if not self.m_touchGroup then
		return
	end
    for i,v in ipairs(self.m_touchGroup.m_btns) do
        local txt = v.m_btnTxt
        if txt then
            txt:setColor(idx == i and fontColor_select or fontColor_unselect)
        end
    end
end
---------------------------------------------------------------------------------------------
-- addInfoLayer -- 添加装备展示、切换页面
---------------------------------------------------------------------------------------------
function PveBagView:addInfoLayer(params, touchPos)
    if self:tryClearPopInfoLayer() then
        return
    end
    local curLayer = Drequire('game.PVE2023.PveBag.PveBagInfoLayer'):create(params)
    curLayer:setTag(POP_INOF_TAG)
    local layerPos = self.ui.m_infoBase:convertToNodeSpace(touchPos)
    -- 适配下layer的位置
    if layerPos.y > 0 then
        layerPos.y = layerPos.y - 160
        curLayer.ui.m_arrowSpr:setFlipY(true)
        curLayer.ui.m_arrowSpr:setPosition(ccp(80 + layerPos.x, 170))
    else
        layerPos.y = layerPos.y + 160
        curLayer.ui.m_arrowSpr:setPosition(ccp(80 + layerPos.x, - 10))
    end
    curLayer:setPosition(ccp(0, layerPos.y))
    self.ui.m_infoBase:removeAllChildren()
    self.ui.m_infoBase:addChild(curLayer)
    -- 防止创建layer后被删除
    self.m_onAddInfoLayer = true
    self.m_tableView.m_tableView:setTouchEnabled(false)
end
---------------------------------------------------------------------------------------------
-- tryClearPopInfoLayer -- 触摸结束
---------------------------------------------------------------------------------------------
function PveBagView:tryClearPopInfoLayer()
    local curLayer = self.ui.m_infoBase:getChildByTag(POP_INOF_TAG)
    if curLayer then
        curLayer:removeFromParent()
        self.m_tableView.m_tableView:setTouchEnabled(true)
        return true
    end
end
---------------------------------------------------------------------------------------------
-- onTouchBegan -- 触摸开始
---------------------------------------------------------------------------------------------
function PveBagView:onTouchBegan(x, y)
    self.touchX = x
    self.touchY = y
    self.touchType = 1
    return true
end
---------------------------------------------------------------------------------------------
-- onTouchMoved -- 触摸移动
---------------------------------------------------------------------------------------------
function PveBagView:onTouchMoved(x, y)
    if self.touchType == 1 and ccpSquareDistance(cc.p(self.touchX, self.touchY), cc.p(x, y)) > 200 then
        self.touchType = nil
    end
end
---------------------------------------------------------------------------------------------
-- onTouchEnded -- 触摸结束
---------------------------------------------------------------------------------------------
function PveBagView:onTouchEnded(x, y)
    if self.touchType == 1 then
        if self.m_onAddInfoLayer then
            self.m_onAddInfoLayer = false
        else
            self:tryClearPopInfoLayer()
        end
    end
end

function PveBagView:onAndroidKeyBack(keyCode, event)
    if keyCode == cc.KeyCode.KEY_ESCAPE then
        self:removeFromParent()
    end
end

---------------------------------------------------------------------------------------------
-- onClickDeliverGoods -- 道具交付
---------------------------------------------------------------------------------------------
function PveBagView:onClickDeliverGoods()
    local num = 0
    for k, v in pairs (self.m_discartSelectData or {}) do
        num = num + v.num
    end
    if num < 1 then
        return
    end
    local function doDeliverGoods()
        local selectData = self.m_discartSelectData
        local deleteData = {}
        local pArr = CCArray:create()
        for _, v in pairs(selectData) do
            if v.num > 0 then
                local dict = CCDictionary:create()
                dict:setObject(CCString:create(v.itemId), "id")
                dict:setObject(CCInteger:create(v.num), "values")
                pArr:addObject(dict)
                table.insert(deleteData,v)
            end
        end
        self.parentIns:reqPay(pArr, 1)
    end
    local warningTips = getLang('52631095')
    YesNoDialog:call("showYesNoFun", warningTips, cc.CallFunc:create(doDeliverGoods), getLang("confirm"), nil, getLang("cancel_btn_label"))
end

---------------------------------------------------------------------------------------------
-- checkInNormalMode -- 检查是否处于正常模式中
---------------------------------------------------------------------------------------------
function PveBagView:checkInNormalMode()
    return self.m_inSelectMode == PVE_BAG_SELECT_MODE.NORMAL_MODE
end
---------------------------------------------------------------------------------------------
-- addDiscardSelect -- 选择一个要丢弃的装备
---------------------------------------------------------------------------------------------
function PveBagView:addDiscardSelect(itemData)
    if table.isNilOrEmpty(self.m_discartSelectData) then
        self.m_discartSelectData = {}
    end

    if table.isNilOrEmpty(self.m_discartSelectData[itemData.itemId]) then
        self.m_discartSelectData[itemData.itemId] = {}
    end

    self.m_discartSelectData[itemData.itemId] = itemData
end
---------------------------------------------------------------------------------------------
-- checkInSelect -- 检测是否已选中
---------------------------------------------------------------------------------------------
function PveBagView:checkInSelect(itemData)
    if self.m_discartSelectData 
    and self.m_discartSelectData ~= {} 
    and self.m_discartSelectData[itemData.itemId] 
    and self.m_discartSelectData[itemData.itemId].num > 0 then
        return true
    end
    return false
end

---------------------------------------------------------------------------------------------
-- getSelectItem -- 获取已选中数据
---------------------------------------------------------------------------------------------
function PveBagView:getSelectItem(itemData)
    if self.m_discartSelectData 
    and self.m_discartSelectData ~= {} 
    and self.m_discartSelectData[itemData.itemId] 
    and self.m_discartSelectData[itemData.itemId].num > 0 then
        return self.m_discartSelectData[itemData.itemId]
    end
    return {}
end

---------------------------------------------------------------------------------------------
-- setSelectMode -- 设置选中模式
---------------------------------------------------------------------------------------------
function PveBagView:setSelectMode(mode)
    if self.m_inSelectMode == mode then
        return
    end
    if mode == PVE_BAG_SELECT_MODE.NORMAL_MODE then
        self.ui.m_btnDeliverGoods:setVisible(false)
    elseif mode == PVE_BAG_SELECT_MODE.DELIVER_MODE then
        self.ui.m_btnDeliverGoods:setVisible(true)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnDeliverGoods, getLang('52630447'))
    end
    self.m_inSelectMode = mode
end


return PveBagView