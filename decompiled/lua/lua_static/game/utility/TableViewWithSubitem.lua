--[[
    TableViewWithSubitem
    带有子元素展开的 TableView

    注意：目前只支持纵向滚动列表！横向一般不会需要子元素展开

    常用方法：
        【1】创建：
            local delegate = {
                -- tableCellTouched      = function(tab, cell) self:tableCellTouched(tab, cell) end,
                cellSizeForTable         = function(table, idx, is_open) return self:cellSizeForTable(table, idx, is_open) end,
                numberOfCellsInTableView = function(table) return self:numberOfCellsInTableView(table) end,
                createCellAtIndex        = function(idx, cell_data, parent) return Drequire("game.xxx.xxxCell"):create(idx, cell_data, parent) end,
            }
            local size = self.ui.m_listNode:getContentSize()
            self.m_anyTableView = Drequire("game.utility.TableViewWithSubitem"):create(size, delegate)
            self.ui.m_listNode:addChild(self.m_anyTableView)

        【2】设置或刷新列表数据：
            self.m_anyTableView:reloadData(table_data)

            -------------------------------
            table_data 格式要求：
                描述Cell的数据为数组格式，描述Cell的子元素数据可以是数组，也可以是包含数据数组的其他形式（其他形式需重载 TableViewCellWithSubitem:getAllSubitemData）

                常用格式：二维数组形式
                    "table_data" = {
                        -- 1号Cell数据
                        1 = {
                            1 = {
                                ...      -- * 1号子元素数据
                            },
                            2 = {
                                ...      -- * 2号子元素数据
                            },
                        }
                        -- 2号Cell数据
                        2 = {
                            1 = {
                                ...      -- * 1号子元素数据
                            },
                        }
                    }

                其它格式：需重载 TableViewCellWithSubitem:getAllSubitemData，指定 table_data.data 作为返回值
                    "table_data" = {
                        -------- 1号Cell数据
                        1 = {
                            "data" = {
                                1 = {
                                    ...      -- * 1号子元素数据
                                },
                            },
                            "xxx" = "xxxx"
                            "可以写一些其它描述字段"
                        },
                        -------- 2号Cell数据
                        2 = {
                            "data" = {
                                1 = {
                                    ...      -- * 1号子元素数据
                                },
                            },
                            "可以写一些其它描述字段"
                        }
                    }
]]

local TableViewWithSubitem = class("TableViewWithSubitem", function()
    return CCNode:create()
end)


--[[
    * 构造函数
    * 参数：
        * viewSize     -- * 必选，TableView的大小
        * delegate     -- * 必选，代理方法
            -- 代理方法包含：
                -- tableCellTouched         -- ？可选，默认触摸方法只负责展开Cell的子元素
                -- cellSizeForTable         -- * 必选，获取Cell的大小
                -- numberOfCellsInTableView -- * 必选，获取Cell数量
                -- createCellAtIndex          -- * 必选，创建Cell

    ---------------------------------------------
    delegate案例：
        local delegate = {
            tableCellTouched         = function(tab, cell) self:tableCellTouched(tab, cell) end,
            cellSizeForTable         = function(table, idx, is_open) return self:cellSizeForTable(table, idx, is_open) end,
            numberOfCellsInTableView = function(table) return self:numberOfCellsInTableView(table) end,
            createCellAtIndex        = function(idx, cell_data, parent) return Drequire("game.RoleInfo.RoleMilitaryInfoCell"):create(idx, cell_data, parent) end,
        }
]]
function TableViewWithSubitem:ctor(viewSize, delegate)
    if not viewSize or not self:checkDelegateIsLegal(delegate) then
        return
    end

    self.m_open_state = {} -- 元素展开状态
    self.m_table_data = {} -- 列表数据

    self:setDelegate(delegate)
    self.m_viewSize = viewSize
    self.m_tableView = cc.TableView:create(self.m_viewSize)
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:setDelegate()
    self.m_tableView:registerScriptHandler(function(tab, cell) self:tableCellTouched(tab, cell) end, cc.TABLECELL_TOUCHED)
    self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
    self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self:addChild(self.m_tableView)

    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        elseif event == "cleanup" then
            self:onCleanup()
        end
    end
    self:registerScriptHandler(onNodeEvent)
end



--[[
    * 创建 TableViewWithSubitem
    * 参数：
        * viewSize     -- * 必选，TableView的大小
        * delegate     -- * 必选，代理方法
]]
function TableViewWithSubitem:create(viewSize, delegate)
	local view = TableViewWithSubitem.new(viewSize, delegate)
	if view then
		return view
	end

	return nil
end


--[[
    * 检查delegate合法性
    * 参数：
		* delegate    格式要求见构造函数

	* 返回：
        * bool
]]
function TableViewWithSubitem:checkDelegateIsLegal(delegate)
    -- 除了tableCellTouched，其它方法必须提供
    return delegate and delegate.cellSizeForTable and delegate.numberOfCellsInTableView and delegate.createCellAtIndex
end


--[[
    * 设置或刷新列表内容
    * 参数：
        * 列表数据    数据格式要求见开头
]]
function TableViewWithSubitem:reloadData(table_data)
    self:setTableData(table_data)
    self.m_tableView:reloadData()
end


--[[
    * 设置列表数据
    * 参数：
        * 列表数据    数据格式要求见开头
]]
function TableViewWithSubitem:setTableData(table_data)
    self.m_table_data = table_data
end


--[[
    * 设置delegate
    * 参数：
        * delegate    格式要求见构造函数
]]
function TableViewWithSubitem:setDelegate(delegate)
    self.m_delegate = delegate
end


--[[
    * Cell触摸响应，默认只执行子元素展开，如果delegate定义了tableCellTouched，会在展开后执行
    * 参数：
        * tab    -- 列表
        * cell    -- 触摸的Cell
]]
function TableViewWithSubitem:tableCellTouched(tab, cell)
    if cell then
        local node = cell:getChildByTag(666)
        if node and node.isTouchEnable then
            local realIdx = node.m_idx
            local oldWidth, oldHeight = self:cellSizeForTable(self.m_tableView, realIdx - 1)
            local offset = self.m_tableView:getContentOffset()
            
            if self.m_open_state[realIdx] == 1 then
                self.m_open_state[realIdx] = 0
            else
                self.m_open_state[realIdx] = 1
            end

            self.m_tableView:reloadData()
            local totalHeight = 0
            for i = #self.m_table_data, 1, -1 do
                if i > realIdx then
                    local w, h = self:cellSizeForTable(self.m_tableView, i - 1)
                    totalHeight = totalHeight + h
                end
            end

            local curWidth, curHeight = self:cellSizeForTable(self.m_tableView, realIdx - 1)
            local viewHeight = self.m_tableView:getViewSize().height
            local deltaY = curHeight - (viewHeight - (totalHeight + offset.y) - oldHeight) - oldHeight
            offset.y = offset.y - deltaY
            local minOffset = self.m_tableView:minContainerOffset().y
            local maxOffset = self.m_tableView:maxContainerOffset().y
            if offset.y < minOffset then
                offset.y = minOffset
            end
            if minOffset <= maxOffset and offset.y > maxOffset then
                offset.y = maxOffset
            end
            self.m_tableView:setContentOffset(offset)

            if self.m_delegate and self.m_delegate.tableCellTouched then
                self.m_delegate.tableCellTouched(tab, cell)
            end
        end
    end
end


--[[
    * Cell触摸响应，默认只执行子元素展开，如果delegate定义了tableCellTouched，会在子元素展开后自动调用
    * 参数：
        * tab    -- 列表
        * cell    -- 触摸的Cell
]]
function TableViewWithSubitem:cellSizeForTable(tab, idx)
    if not self.m_delegate then
        return 0, 0
    end

    return self.m_delegate.cellSizeForTable(tab, idx, self.m_open_state[idx+1])
end


--[[
    * 创建/获取Cell
    * 参数：
        * tab    -- 列表
		* idx     -- Cell下标，从 0 开始

	* 返回：
        * Cell节点

    注意：delegate必须定义 createCellAtIndex 方法用于创建新的Cell
]]
function TableViewWithSubitem:tableCellAtIndex(tab, idx)
    if not self.m_delegate then
        return nil
    end

    local real_idx = idx + 1
    if (real_idx > #self.m_table_data) then
        return nil
    end

    local cell = tab:dequeueCell()
    if (cell) then
        local node = cell:getChildByTag(666)
        node:setData(real_idx, self.m_table_data[real_idx], self)
    else
        local node = self.m_delegate.createCellAtIndex(real_idx, self.m_table_data[real_idx], self)
        if node then
            node:setTag(666)
            cell = cc.TableViewCell:create()
            cell:addChild(node)
        end
    end
    return cell
end


--[[
    * 获取Cell数量
    * 返回：
        * Cell数量

    * delegate必须定义 numberOfCellsInTableView 方法用于获取Cell数量
]]
function TableViewWithSubitem:numberOfCellsInTableView(tab)
    if (not self.m_delegate) then
        return 0
    end

    return self.m_delegate.numberOfCellsInTableView(tab)
end



function TableViewWithSubitem:onEnter()
    -- body
end

function TableViewWithSubitem:onExit()
    -- body
end

function TableViewWithSubitem:onCleanup()
    self = nil
end


-------------------  下面的方法一般用不上  -------------------

-- 暂时只支持纵向滚动的TableView，横向一般不需要子元素展开
-- function TableViewWithSubitem:setDirection(direction)
--     self.direction = direction
--     self.m_tableView:setDirection(direction)
-- end

function TableViewWithSubitem:setVerticalFillOrder(order)
    self.m_tableView:setVerticalFillOrder(order)
end

function TableViewWithSubitem:setTouchEnabled(enable)
    self.m_tableView:setTouchEnabled(enable)
end

function TableViewWithSubitem:setSwallowsTouches(...)
    self.m_tableView:setSwallowsTouches(...)
end

function TableViewWithSubitem:setContentOffset(...)
    self.m_tableView:setContentOffset(...)
end

function TableViewWithSubitem:setContentSize(size)
    self.m_viewSize = size
    self.m_tableView:setViewSize(size)
    self.m_tableView:setContentSize(size)
end

function TableViewWithSubitem:getContainer()
    return self.m_tableView:getContainer()
end

function TableViewWithSubitem:getContentSize()
    return self.m_tableView:getContentSize()
end

function TableViewWithSubitem:getContentOffset()
       return self.m_tableView:getContentOffset()
end

function TableViewWithSubitem:setContentOffset(...)
      self.m_tableView:setContentOffset(...)
end

function TableViewWithSubitem:minContainerOffset()
       return self.m_tableView:minContainerOffset()
end

return TableViewWithSubitem