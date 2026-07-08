---------------------------------------------------------------------------------------------
-- 模块 : COK - PVE 
-- 描述 : PVE 祝福值选择视图
---------------------------------------------------------------------------------------------
local PveEntranceSelectView = class("PveEntranceSelectView", PopupBaseView)
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function PveEntranceSelectView:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"PveEntranceSelectView.ccbi",0,nil,true,{
        'onCloseButtonClick', 'onClickConfirm'
    })
	self:initView()
    self:registerTouchFuncs()
end
---------------------------------------------------------------------------------------------
-- initView -- 初始化视图
---------------------------------------------------------------------------------------------
function PveEntranceSelectView:initView()
    self.m_pveEntranceMgr = PveEntranceMgr.getInstance()
    self.m_commond = self.m_pveEntranceMgr:getEntranceCommod()
    self.m_query = self.m_pveEntranceMgr:getEntranceQuery()
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnConfirm, getLang('confirm'))
    self:initTableView( )
    self:refreshView()
    return true
end
---------------------------------------------------------------------------------------------
-- refreshView -- 刷新视图
---------------------------------------------------------------------------------------------
function PveEntranceSelectView:refreshView()
    local data = self.m_query:getData()
    if not data then
        return
    end
    self.m_convertId = data.convertId
    local convertArr = data.convertArr
    table.sort(convertArr, function(a,b)
        if a.funData and b.funData and a.funData.obtain ~= b.funData.obtain then
            return a.funData.obtain
        elseif a.convertPower ~= b.convertPower then
            return atoi(a.convertPower) > atoi(b.convertPower)
        else
            return atoi(a.id) > atoi(b.id)
        end
    end)
    self.ui.m_titleTxt:setString(getLang(convertArr[1].mainData.name))
    self.topDesc = convertArr[1].mainData.desc
    self.topMinPower = atoi(data.minPower)
    self:setDescStr(data)
    self.m_data = convertArr
    local offset = self.m_tableView:getContentOffset()
    self.m_tableView:reloadData()
end
---------------------------------------------------------------------------------------------
-- getEffectArr -- 获得属性加成 
---------------------------------------------------------------------------------------------
function PveEntranceSelectView:getEffectArr(data)
    local effecArr = {}
    table.insert(effecArr, data.scoreSFS["1"] .. "%")
    table.insert(effecArr, data.scoreSFS["2"] .. "%")
    table.insert(effecArr, data.scoreSFS["3"] .. "%")
    return effecArr
end
---------------------------------------------------------------------------------------------
-- setDescStr -- 设置desc
---------------------------------------------------------------------------------------------
function PveEntranceSelectView:setDescStr(data)
    local effecArr = self:getEffectArr(data)
    local des = getLang(self.topDesc, self.topMinPower, effecArr[1], effecArr[2], effecArr[3])
    if self.ruleContent then
        self.ruleContent:setString(des)
    else
        self:addExplainDes(des)
    end
    
end
---------------------------------------------------------------------------------------------
-- onEnter -- 进入视图 
---------------------------------------------------------------------------------------------
function PveEntranceSelectView:onEnter()
    UIComponent:call("showPopupView", 1)
end
---------------------------------------------------------------------------------------------
-- onExit -- 离开视图  
---------------------------------------------------------------------------------------------
function PveEntranceSelectView:onExit()
end
---------------------------------------------------------------------------------------------
-- onCleanup -- 清理视图 
---------------------------------------------------------------------------------------------
function PveEntranceSelectView:onCleanup()
    gNotifierCenter:ignoreScope(self)
end
---------------------------------------------------------------------------------------------
-- initTableView -- 初始化tableview
---------------------------------------------------------------------------------------------
function PveEntranceSelectView:initTableView( )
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
end
---------------------------------------------------------------------------------------------
-- gridAtIndex -- 初始化Node
---------------------------------------------------------------------------------------------
function PveEntranceSelectView:gridAtIndex(tab, idx)
    if table.isNilOrEmpty(self.m_data) then
        return
    end
    local luaIdx = idx + 1
    local data = self.m_data
    if luaIdx > #data then return end

    local cell = tab:dequeueGrid()
    if not cell then 
        cell = Drequire("game.PVE2023.PveEntrance.View.PveEntranceSelectNode"):create() 
    end
    local param = {
        nodeData = data[luaIdx],
        parentView = self
    }
    cell:refreshCell(param, idx)
    return cell
end
---------------------------------------------------------------------------------------------
-- numberOfCellsInTableView -- 列数
---------------------------------------------------------------------------------------------
function PveEntranceSelectView:numberOfCellsInTableView()
    local data = self.m_data
    return data and math.ceil(#data / 3) or 3
end
---------------------------------------------------------------------------------------------
-- numberOfGridsInCell -- 每列的grid数量
---------------------------------------------------------------------------------------------
function PveEntranceSelectView:numberOfGridsInCell()
    return 3
end
---------------------------------------------------------------------------------------------
-- gridSizeForTable -- grid大小
---------------------------------------------------------------------------------------------
function PveEntranceSelectView:gridSizeForTable()
    return 160, 180
end
---------------------------------------------------------------------------------------------
-- onTouchBegan -- 触摸开始
---------------------------------------------------------------------------------------------
function PveEntranceSelectView:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_sprBg, x, y) then
        self.touchType = 1
    end
    return true
end
---------------------------------------------------------------------------------------------
-- onTouchMoved -- 触摸移动
---------------------------------------------------------------------------------------------
function PveEntranceSelectView:onTouchMoved(x, y)
end
---------------------------------------------------------------------------------------------
-- onTouchEnded -- 触摸结束
---------------------------------------------------------------------------------------------
function PveEntranceSelectView:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_sprBg, x, y)==false then
        self:closeSelf()
    end
end
---------------------------------------------------------------------------------------------
-- onCloseButtonClick -- 点击关闭按钮
---------------------------------------------------------------------------------------------
function PveEntranceSelectView:onCloseButtonClick()
    self:closeSelf()
end
---------------------------------------------------------------------------------------------
-- checkSelected -- 检查是否选中
---------------------------------------------------------------------------------------------
function PveEntranceSelectView:checkSelected(convertId)
    return self.m_convertId == convertId
end
---------------------------------------------------------------------------------------------
-- setSelectId -- 设置选择转换id
---------------------------------------------------------------------------------------------
function PveEntranceSelectView:setSelectId(convertId)
    if self.m_convertId == convertId then
        return
    end
    self.m_convertId = convertId
    self.m_tableView:reloadData()

    local data = table.find(self.m_data, function(cur) 
        return cur.id == convertId
    end)
    self:setDescStr(data)
end
---------------------------------------------------------------------------------------------
-- onClickConfirm -- 点击确认
---------------------------------------------------------------------------------------------
function PveEntranceSelectView:onClickConfirm()
    if not string.isNilOrEmpty(self.m_convertId) then
        local data = self.m_query:getData()
        if self.m_convertId == data.convertId then
            -- 52630195=本次未修改
            LuaController:flyHint("", "", getLang("52630195"))
        else
            self.m_commond:reqSelectConvert(self.m_convertId)
        end
    end
    self:closeSelf()
end

---------------------------------------------------------------------------------------------
-- addExplainDes -- 添加说明
---------------------------------------------------------------------------------------------
function PveEntranceSelectView:addExplainDes(desc)
	local scrollView = cc.ScrollView:create()
    local viewSize = self.ui.m_layerContent:getContentSize()
    viewSize = CCSize(viewSize.width, viewSize.height)
    scrollView:setViewSize(viewSize)
    scrollView:setPosition(CCPoint(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    self.ui.m_layerContent:addChild(scrollView)

    local ruleContent = cc.Label:createWithSystemFont("", "Helvetica", 18, cc.size(viewSize.width,0))
    ruleContent:setString(desc)
    ruleContent:setColor(cc.c3b(171, 171, 171))
    scrollView:addChild(ruleContent)
    local size = ruleContent:getContentSize()
    scrollView:setContentSize(size)
    scrollView:setContentOffset(ccp(0, viewSize.height - size.height))
    if size.height < viewSize.height then
        scrollView:setTouchEnabled(false)    
    end
    self.ruleContent = ruleContent
end

return PveEntranceSelectView
