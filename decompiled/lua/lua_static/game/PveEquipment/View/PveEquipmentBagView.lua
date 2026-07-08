---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE装备背包视图类
---------------------------------------------------------------------------------------------
local fontColor_unselect = cc.c3b(166, 171, 176)
local fontColor_select = cc.c3b(251, 235, 187)
local PveEquipmentBagView = class("PveEquipmentBagView", cc.Layer)
local NUM_CELLS = 4
local DEFAULT_ROW = 10
local CELL_WIDTH = 150
local CELL_HEIGHT = 120
local POP_INOF_TAG = 66666
local SELECT_DELETE_COLORS = 6
local PVE_EQUIP_BAG_SELECT_MODE = {
    NORMAL_MODE = 1,    --正常模式
    SELECT_MODE = 2,    --选择模式
    DISCART_MODE = 3,   --丢弃模式，一旦选择任意背包道具，则为丢弃模式
    DELIVER_MODE = 4,   --任意交付模式 -- 建筑上的功能
}
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function PveEquipmentBagView:ctor(viewSize)
    CCLoadSprite:doResourceByCommonIndex(308,true)
    CCLoadSprite:call("loadDynamicResourceByName", "PveEquipment_face")
    utils.getExtendClass( "Template_ui" ):create(self,"PveEquipmentBagView.ccbi",0,viewSize,true,{
        "onClickClose","onInEquipClick","onClickSelect","onBtnSelectColor"
    })
	self:initView()
    
end
---------------------------------------------------------------------------------------------
-- initView -- 初始化视图 
---------------------------------------------------------------------------------------------
function PveEquipmentBagView:initView()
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
    
    gNotifierCenter:listen(PveEquipmentEvents.ON_BAG_EQUIPMENT_DATA_BACK, self.refreshView, self)
    gNotifierCenter:listen(PveEquipmentEvents.TAKE_OFF_EQUIPMENT_BACK, self.refreshView, self)
    gNotifierCenter:listen(PveEquipmentEvents.PUT_ON_EQUIPMENT_BACK, self.refreshView, self)
    gNotifierCenter:listen(PveEquipmentEvents.DISCARD_EQUIPMENT_BACK, self.refreshView, self)
    gNotifierCenter:listen(PveEquipmentEvents.ON_INEQUIP_DATA_BACK, self.refreshView, self)
    gNotifierCenter:listen(PveEquipmentEvents.ON_SELECT_DELETE_COLOR, self.refreshSelectColor, self)
    self.m_equipCommond = PveEquipmentMgr.getInstance():getEquipCommod()
    self.m_equipQuery = PveEquipmentMgr.getInstance():getEquipQuery()
    self.m_equipUitls = PveEquipmentMgr.getInstance():getEquipUtils()

    self:setSwallowsTouches(true)
    self.ui.m_btnType1:setSwallowsTouches(false)
    self.ui.m_btnType2:setSwallowsTouches(false)
    self:setSelectMode(PVE_EQUIP_BAG_SELECT_MODE.NORMAL_MODE)
    self.ui.m_titleTxt:setString(getLang('119027'))
    self:initTableView()
    self:setSwitch()
    self.m_equipCommond:setSelectDeleteColor(0)
    self.ui.m_txt:setString(getLang('52630034'))
    self:initSelectData()
    -- self:refreshWearEquip()
    self.m_equipCommond:reqData()
	return true
end

---------------------------------------------------------------------------------------------
-- setParentIns -- 父类
---------------------------------------------------------------------------------------------
function PveEquipmentBagView:setParentIns(parentIns)
    self.parentIns = parentIns
end

---------------------------------------------------------------------------------------------
-- setIsBuildDeliver -- 是否是建筑任意交付
---------------------------------------------------------------------------------------------
function PveEquipmentBagView:setIsBuildDeliver(isBuildDeliver)
    self.isBuildDeliver = isBuildDeliver
end

---------------------------------------------------------------------------------------------
-- initSelectData -- 初始化快速选择数据
---------------------------------------------------------------------------------------------
function PveEquipmentBagView:initSelectData()
    for i = 1, SELECT_DELETE_COLORS do
        local cellNode = Drequire('game.PveEquipment.View.PveEquipmentBagSelectCell'):create()
        local params = {}
        cellNode:refreshCell(params, i)
        cellNode:setPosition(ccp(0, 220 - 35 * i))
        self.ui.m_selectCellRoot:addChild(cellNode)
    end
    self.ui.m_selectList:setVisible(false)
    self.ui.m_selSpr:setFlipY(self.ui.m_selectList:isVisible())
end
---------------------------------------------------------------------------------------------
-- refreshSelectColor -- 刷新颜色选择
---------------------------------------------------------------------------------------------
function PveEquipmentBagView:refreshSelectColor()
    if table.isNilOrEmpty(self.m_data) then
        return
    end
    self.ui.m_selectList:setVisible(false)
    self.ui.m_selSpr:setFlipX(self.ui.m_selectList:isVisible())
    local curSelColor = self.m_equipQuery:getSelectDeleteColor()
    self.ui.m_selectTxtNode:removeAllChildren()
    local scrollView = cc.ScrollView:create()
    if curSelColor == 1 then
        scrollView:setViewSize(cc.size(90, 35))
        self.ui.m_selectTxtNode:setPositionX(-35)
    else
        scrollView:setViewSize(cc.size(110, 35))
        self.ui.m_selectTxtNode:setPositionX(-55)
    end
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setPosition(cc.p(0,0))
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.ui.m_selectTxtNode:addChild(scrollView)
    local label,width = self.m_equipQuery:getSelectTxtByColor(curSelColor, self.ui.m_txt)
    self.ui.m_txt:setVisible(false)
    scrollView:setContentSize(cc.size(width, 35))
    scrollView:addChild(label)
    local allDeletEquipData = table.findAll(self.m_data, function(cur)
        if type(cur) == "number" and cur <= 0 then
            return false
        else
            return cur._xmlData and atoi(cur._xmlData.quality) < curSelColor
        end
    end)
    self.m_discartSelectData = {}
    if table.isNilOrEmpty(allDeletEquipData) then
        self:setSelectMode(PVE_EQUIP_BAG_SELECT_MODE.SELECT_MODE)
    else
        for _,equipData in ipairs(allDeletEquipData) do
            self.m_discartSelectData[equipData.uuid] = equipData
        end
        self:setSelectMode(PVE_EQUIP_BAG_SELECT_MODE.DISCART_MODE)
        if self.isBuildDeliver then
            self:setSelectMode(PVE_EQUIP_BAG_SELECT_MODE.DELIVER_MODE)
        end
    end
    self:refreshTableViewData()
end
---------------------------------------------------------------------------------------------
-- onBtnSelectColor -- 点击选择颜色
---------------------------------------------------------------------------------------------
function PveEquipmentBagView:onBtnSelectColor()
    self.ui.m_selectList:setVisible(not self.ui.m_selectList:isVisible())
    self.ui.m_selSpr:setFlipX(self.ui.m_selectList:isVisible())
end
---------------------------------------------------------------------------------------------
-- onEnter -- 进入视图 
---------------------------------------------------------------------------------------------
function PveEquipmentBagView:onEnter()
    self:setTouchMode(cc.TOUCHES_ONE_BY_ONE)
    -- UIComponent:call("showPopupView", 1)
    self.m_equipCommond:reqWearEquipmentData()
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
function PveEquipmentBagView:onExit()
    cc.Director:getInstance():getEventDispatcher():removeEventListener(self.m_listerner)
end
---------------------------------------------------------------------------------------------
-- onCleanup -- 清理视图 
---------------------------------------------------------------------------------------------
function PveEquipmentBagView:onCleanup()
    gNotifierCenter:ignoreScope(self)
end
---------------------------------------------------------------------------------------------
-- onClickClose -- 点击关闭按钮
---------------------------------------------------------------------------------------------
function PveEquipmentBagView:onClickClose()
    self:removeFromParent()
end
---------------------------------------------------------------------------------------------
-- refreshView -- 刷新视图
---------------------------------------------------------------------------------------------
function PveEquipmentBagView:refreshView()
    self:tryClearPopInfoLayer()
    --锁定区域
    local maxLockNum = self.m_equipQuery:getLockLimitNum()
   -- maxLockNum = 5
    
    local raw = math.ceil(maxLockNum/NUM_CELLS)
    self.ui.m_nodeLock:setContentSize(cc.size(600,raw * CELL_HEIGHT + 10))
    self.ui.m_sprBg:setContentSize(cc.size(600,raw * CELL_HEIGHT + 10))
    self.ui.m_sprBg:setPositionX(280)
    self.ui.m_nodeLockSpr:setPositionX(280)
    self.ui.m_nodeLock:setVisible(maxLockNum > 0)
    self.lockRaw = raw
    local bagData = self.m_equipQuery:getCurBagData()
  
    local listData = {}
    if self.m_curIdx == 1 then
        listData = table.findAll(bagData, function(cur)
            return cur.on ~= '1'
        end)
    else
        listData = table.findAll(bagData, function(cur)
            return (cur._xmlData and cur._xmlData.type == tostring(self.m_curIdx-1) or (cur.lock and  cur.lock == "1")) and cur.on ~= '1'
        end)
    end
    table.sort(listData, function(a,b)
        if a.lock and b.lock and a.lock ~= b.lock then
            return tonumber(a.lock) > tonumber(b.lock)
        elseif a._xmlData.quality ~= b._xmlData.quality then
            return atoi(a._xmlData.quality) > atoi(b._xmlData.quality)
        elseif a.power ~= b.power then
            return atoi(a.power) > atoi(b.power)
        else
            return atoi(a.uuid) < atoi(b.uuid)
        end
    end)
    if maxLockNum > 0 then
        local lockLastNum = 0
        for i=1,#listData do
            if listData[i].lock and listData[i].lock == "1" then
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
    self.m_tableView:reloadData()
    self:refreshWearEquip()

    local maxNum = self.m_equipQuery:getLimitNum()
    local curNum = bagData and #bagData or 0
    self.ui.m_limitNum:setString(string.join('', curNum, '/', maxNum))
    local color = curNum >= maxNum and cc.c3b(222,0,0) or cc.c3b(255,255,255)
    self.ui.m_limitNum:setColor(color)
    self.ui.m_nodeLock:setPositionY(self.m_tableView:getContentSize().height)
end
---------------------------------------------------------------------------------------------
-- refreshTableViewData -- 刷新tableview，记录位移offset
---------------------------------------------------------------------------------------------
function PveEquipmentBagView:refreshTableViewData()
    local offset = self.m_tableView.m_tableView:getContentOffset()
    self.m_tableView:reloadData()
    if not self.m_hadInit then
        self.m_hadInit = true
    else
        self.m_tableView.m_tableView:setContentOffset(offset)
    end
end
---------------------------------------------------------------------------------------------
-- refreshWearEquip -- 刷新装备中的装备
---------------------------------------------------------------------------------------------
function PveEquipmentBagView:refreshWearEquip()
    self.ui.m_wearBaseNode1:removeAllChildren()
    self.ui.m_wearBaseNode2:removeAllChildren()
    local allWearEquip = self.m_equipQuery:getCurWearEquipData()
    if not table.isNilOrEmpty(allWearEquip) then
        for _,equip in ipairs(allWearEquip) do
            local equipType = equip._xmlData.type
            local baseNode = self.ui['m_wearBaseNode' .. equipType]
            baseNode:addChild(self.m_equipUitls.createPveEquipIcon(equip.configId, 90,equip.useTimes))
        end
    end
end
---------------------------------------------------------------------------------------------
-- initTableView -- 初始化装备tableview
---------------------------------------------------------------------------------------------
function PveEquipmentBagView:initTableView()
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
function PveEquipmentBagView:gridAtIndex(tab, idx)
    if table.isNilOrEmpty(self.m_data) then
        return
    end
    local luaIdx = idx + 1
    if luaIdx > #self.m_data then return end

    local cell = tab:dequeueGrid()
    if not cell then 
        cell = Drequire("game.PveEquipment.View.PveEquipmentBagCell"):create() 
    end
    local params = {
        parentIns = self,
        equipData = self.m_data[luaIdx],
    } 
    cell:refreshCell(params, idx)
    return cell
end
---------------------------------------------------------------------------------------------
-- numberOfCellsInTableView -- 装备Cell的行数，默认设为10
---------------------------------------------------------------------------------------------
function PveEquipmentBagView:numberOfCellsInTableView()
    return self.m_data and math.ceil(#self.m_data / NUM_CELLS) or 10
end
---------------------------------------------------------------------------------------------
-- numberOfGridsInCell -- 装备Cell的每行数量
---------------------------------------------------------------------------------------------
function PveEquipmentBagView:numberOfGridsInCell()
    return NUM_CELLS
end
---------------------------------------------------------------------------------------------
-- gridSizeForTable -- 装备Cell的宽高
---------------------------------------------------------------------------------------------
function PveEquipmentBagView:gridSizeForTable(tab, idx)
    local height = CELL_HEIGHT
    if idx and self.lockRaw  > 0 and idx + 1 == self.lockRaw + 1 then
        height = CELL_HEIGHT + 20
    end
    return CELL_WIDTH, height
end
---------------------------------------------------------------------------------------------
-- setSwitch -- 设置tab按钮
---------------------------------------------------------------------------------------------
function PveEquipmentBagView:setSwitch(  )
    self.m_curIdx = 1
	local touchGroup = self.m_touchGroup
	if not touchGroup then
		local names = { getLang('140062'), getLang('52630152'), getLang('52630153')}
		local sw = 640
		local bw = sw / #names
		
		touchGroup = Drequire("utils.switchBtnGroup").create({
            btn_names=names,
			size_cfg={sw,62,bw},
            parKey="PveEquipmentBagView",
            fc_cfg = {fontColor_unselect,20}
        },handler(self,self.toggleIdx))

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
function PveEquipmentBagView:toggleIdx( switchIdx )
    if self.m_curIdx == switchIdx then
        return
    end
    self:setTouchGroupFontColor(switchIdx)
	self.m_curIdx = switchIdx
    self:refreshView()
end 
function PveEquipmentBagView:setTouchGroupFontColor( idx )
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
function PveEquipmentBagView:addInfoLayer(params, touchPos)
    if self:tryClearPopInfoLayer() then
        return
    end
    local curLayer = Drequire('game.PveEquipment.View.PveEquipmentInfoLayer'):create(params)
    self.ui.m_infoBase:addChild(curLayer)
    local layerPos = self.ui.m_infoBase:convertToNodeSpace(touchPos)
    -- 适配下layer的位置
    curLayer:trySetOffset(layerPos.x < 0)
    if layerPos.y > 0 then
        layerPos.y = layerPos.y - 300
    else
        layerPos.y = layerPos.y + 10
    end
    curLayer:setPositionY(layerPos.y)
    curLayer:setTag(POP_INOF_TAG)
    if self.isBuildDeliver then
        curLayer:isBtnsVisible(false)
    end

    -- 防止创建layer后被删除
    self.m_onAddInfoLayer = true
    self.m_tableView.m_tableView:setTouchEnabled(false)
    self.ui.m_bgLayer:setVisible(true)
end
---------------------------------------------------------------------------------------------
-- onTouchBegan -- 触摸开始
---------------------------------------------------------------------------------------------
function PveEquipmentBagView:onTouchBegan(x, y)
    self.touchX = x
    self.touchY = y
    self.touchType = 1
    return true
end
---------------------------------------------------------------------------------------------
-- onTouchMoved -- 触摸移动
---------------------------------------------------------------------------------------------
function PveEquipmentBagView:onTouchMoved(x, y)
    if ccpSquareDistance(cc.p(self.touchX, self.touchY), cc.p(x, y)) > 200 then
        self.touchType = nil
    end
end
---------------------------------------------------------------------------------------------
-- onTouchEnded -- 触摸结束
---------------------------------------------------------------------------------------------
function PveEquipmentBagView:onTouchEnded(x, y)
    if self.touchType == 1 then
        if self.m_onAddInfoLayer then
            self.m_onAddInfoLayer = false
        else
            self:tryClearPopInfoLayer()
        end
    end
end
---------------------------------------------------------------------------------------------
-- tryClearPopInfoLayer -- 触摸结束
---------------------------------------------------------------------------------------------
function PveEquipmentBagView:tryClearPopInfoLayer()
    local curLayer = self.ui.m_infoBase:getChildByTag(POP_INOF_TAG)
    if curLayer then
        curLayer:removeFromParent()
        self.ui.m_bgLayer:setVisible(false)
        self.m_tableView.m_tableView:setTouchEnabled(true)
        return true
    end
end
---------------------------------------------------------------------------------------------
-- onInEquipClick -- 点击装备中的装备
---------------------------------------------------------------------------------------------
function PveEquipmentBagView:onInEquipClick(pSender)
    local equipType = pSender:getTag()
    local inEquipData = self.m_equipQuery:getWearEquipByType(equipType)
    if inEquipData then
        local pos = pSender:convertToWorldSpace(cc.p(0,0))
        local param = {
            inEquipType = equipType
        }
        self:addInfoLayer(param, pos)
    elseif self.m_equipQuery:checkEquipInBagByType(equipType) then
        local txt = equipType == 1 and getLang('52630287') or getLang('52630288')
        LuaController:flyHint("", "", txt)
    else
        LuaController:flyHint("", "", getLang('52630289'))
    end
end
---------------------------------------------------------------------------------------------
-- onClickSelect -- 点击快速选择按钮
---------------------------------------------------------------------------------------------
function PveEquipmentBagView:onClickSelect(pSender)
    if utils.delayClickBtn( pSender, 0.1 ) then
        return
    end
    if self.m_inSelectMode == PVE_EQUIP_BAG_SELECT_MODE.SELECT_MODE then
        self:setSelectMode(PVE_EQUIP_BAG_SELECT_MODE.NORMAL_MODE)
        self:refreshTableViewData()
    elseif self.m_inSelectMode == PVE_EQUIP_BAG_SELECT_MODE.NORMAL_MODE then
        self:setSelectMode(PVE_EQUIP_BAG_SELECT_MODE.SELECT_MODE)
        self:refreshTableViewData()
    elseif self.m_inSelectMode == PVE_EQUIP_BAG_SELECT_MODE.DISCART_MODE then
        local function doDeleteEquip()
            local selectData = self.m_discartSelectData
            local pArr = CCArray:create()
            for _,equipData in pairs(selectData) do
                pArr:addObject(CCString:create(equipData.uuid))
            end
            self.m_equipCommond:reqPveEquipDiscardBatch(pArr)
            self.m_hadInit = false
            self.m_discartSelectData = {}
            self:setSelectMode(PVE_EQUIP_BAG_SELECT_MODE.SELECT_MODE)
        end
        --弹出丢弃物品清单
        local deteleData = {}
        for k,v in pairs(self.m_discartSelectData) do
            table.insert(deteleData,v)
        end
         local data = {infos = deteleData,title = getLang("52631052"),desc = getLang("52631053"),okCallBack = doDeleteEquip}
         local view = Drequire("game.PVE2023.PveBag.PveDiscardListView"):create(data,5)
         if view then
             PopupViewController:addPopupView(view)
             view:setCancelBtn()
         end
    elseif self.m_inSelectMode == PVE_EQUIP_BAG_SELECT_MODE.DELIVER_MODE then
        local function doDeliverEquip()
            local selectData = self.m_discartSelectData
            local deleteData = {}
            local pArr = CCArray:create()
            for _,equipData in pairs(selectData) do
                local dict = CCDictionary:create()
                dict:setObject(CCString:create(equipData.uuid), "id")
                pArr:addObject(dict)
                table.insert(deleteData,equipData)
            end
            self.parentIns:reqPay(pArr, 2)
        end
        local warningTips = getLang('52631095')
        YesNoDialog:call("showYesNoFun", warningTips, cc.CallFunc:create(doDeliverEquip), getLang("confirm"), nil, getLang("cancel_btn_label"))
    end
end
---------------------------------------------------------------------------------------------
-- checkInNormalMode -- 检查是否处于正常模式中
---------------------------------------------------------------------------------------------
function PveEquipmentBagView:checkInNormalMode()
    return self.m_inSelectMode == PVE_EQUIP_BAG_SELECT_MODE.NORMAL_MODE
end

---------------------------------------------------------------------------------------------
-- checkInDeliverMode -- 检查是否处于交付模式中
---------------------------------------------------------------------------------------------
function PveEquipmentBagView:checkInDeliverMode()
    return self.m_inSelectMode == PVE_EQUIP_BAG_SELECT_MODE.DELIVER_MODE
end
---------------------------------------------------------------------------------------------
-- addDiscardSelect -- 选择一个要丢弃的装备
---------------------------------------------------------------------------------------------
function PveEquipmentBagView:addDiscardSelect(equipData)
    if self:checkInSelect(equipData) then
        self.m_discartSelectData[equipData.uuid] = nil
        if table.isNilOrEmpty(self.m_discartSelectData) then
            self:setSelectMode(PVE_EQUIP_BAG_SELECT_MODE.SELECT_MODE)
        end
        return
    end
    self.m_discartSelectData = self.m_discartSelectData or {}
    self.m_discartSelectData[equipData.uuid] = equipData
    self:setSelectMode(PVE_EQUIP_BAG_SELECT_MODE.DISCART_MODE)
    if self.isBuildDeliver then
        self:setSelectMode(PVE_EQUIP_BAG_SELECT_MODE.DELIVER_MODE)
    end
end
---------------------------------------------------------------------------------------------
-- checkInSelect -- 检测是否已选中
---------------------------------------------------------------------------------------------
function PveEquipmentBagView:checkInSelect(equipData)
    if self.m_discartSelectData 
    and self.m_discartSelectData ~= {} 
    and self.m_discartSelectData[equipData.uuid] then
        return true
    end
    return false
end
---------------------------------------------------------------------------------------------
-- setSelectMode -- 设置选中模式
---------------------------------------------------------------------------------------------
function PveEquipmentBagView:setSelectMode(mode)
    if self.m_inSelectMode == mode then
        return
    end
    if mode == PVE_EQUIP_BAG_SELECT_MODE.NORMAL_MODE then
        self.ui.m_selectNode:setVisible(false)
        self.ui.m_btnSelect:setPositionX(0)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnSelect, getLang('105149'))
    elseif mode == PVE_EQUIP_BAG_SELECT_MODE.SELECT_MODE then
        self.ui.m_selectNode:setVisible(true)
        self.ui.m_btnSelect:setPositionX(100)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnSelect, getLang('108532'))
    elseif mode == PVE_EQUIP_BAG_SELECT_MODE.DISCART_MODE then
        self.ui.m_selectNode:setVisible(true)
        self.ui.m_btnSelect:setPositionX(100)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnSelect, getLang('52630276'))
    elseif mode == PVE_EQUIP_BAG_SELECT_MODE.DELIVER_MODE then
        self.ui.m_selectNode:setVisible(true)
        self.ui.m_btnSelect:setPositionX(100)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnSelect, getLang('52630448'))
    end
    self.m_inSelectMode = mode
end

function PveEquipmentBagView:onAndroidKeyBack(keyCode, event)
    if keyCode == cc.KeyCode.KEY_ESCAPE then
        self:removeFromParent()
    end
end

return PveEquipmentBagView
