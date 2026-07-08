--[[
    TableViewCellWithSubitem
    带有子元素展开的TableView的Cell
    以后带有子元素展开的Cell直接继承此类，并实现下面要求重载的方法即可

    注意：目前只支持纵向滚动列表！横向一般不会需要子元素展开

    * 必须重载：
        【1】createSubitem              创建子元素
        【2】subitemHeight              子元素高度
        【3】getSelfOpenedPositionY     展开后自身所在位置
        【4】getSubitemOpenedPosition   展开后子元素位置

    ? 可选重载：
        【1】initViewExtend             扩展初始化
        【2】setDataExtend              扩展刷新显示

    --------------------------
    继承：
        local TableViewCellWithSubitem = Drequire("game.utility.TableViewCellWithSubitem")
        local XxxCell = class("XxxCell", TableViewCellWithSubitem)
]]

local TableViewCellWithSubitem = class("TableViewCellWithSubitem", function()
    return cc.Layer:create()
end)


--[[
    * 创建Cell
    * 参数：
        * real_idx      -- Cell所属下标，从 1 开始
        * cell_data     -- Cell对应的数据
        * parent_view   -- Cell所属的 TableViewWithSubitem，用于获取数据

    * 重载（可选）
]]
function TableViewCellWithSubitem:create(real_idx, cell_data, parent_view)
    local view = TableViewCellWithSubitem.new()
    if view:initView(real_idx, cell_data, parent_view) then
        return view
    end
    return false
end


function TableViewCellWithSubitem:ctor()

end


--[[
    * 用于初始化
    * 最好不要重载，需要扩展的话，写在 initViewExtend 里面
]]
function TableViewCellWithSubitem:initView(real_idx, cell_data, parent_view)
    -- 为了避免继承后，加入其它节点（比如背景）时遮挡子元素，子元素localZOrder设为1000
    self.m_subitemNode = cc.Node:create()
    self:addChild(self.m_subitemNode, 1000)

    -- 存储所有子元素节点
    self.subitemNodeTable = {}
    -- 可以控制节点触摸
    self.isTouchEnable = true

    -- 初始化扩展
    self:initViewExtend(real_idx, cell_data, parent_view)
    -- 设置数据
    self:setData(real_idx, cell_data, parent_view)
    return true
end


--[[
    * 用于刷新显示
    * 最好不要重载，需要扩展的话，写在 setDataExtend 里面
]]
function TableViewCellWithSubitem:setData(idx, cell_data, parent_view)
    self.m_idx = idx
    self.m_cell_data = cell_data
    self.m_view = parent_view

    local state = self.m_view.m_open_state[self.m_idx]
    if state == 1 then
        local all_sub_data = self:getAllSubitemData()
        local subitem_count = #all_sub_data
        self:setPositionY(self:subitemHeight() * subitem_count)
        self.m_subitemNode:setVisible(true)
        for i, v in ipairs(all_sub_data) do
            local subitem = self.subitemNodeTable[i]
            if subitem == nil then
                subitem = self:createSubitem(v)
                self.subitemNodeTable[i] = subitem
                self.m_subitemNode:addChild(subitem)
            else
                subitem:setData(v)
            end
            local pos = self:getSubitemOpenedPosition(i)
            subitem:setPosition(pos)
        end

        for i, v in ipairs(self.subitemNodeTable) do
            self.subitemNodeTable[i]:setVisible(i <= subitem_count)
        end

        self:setPositionY(self:getSelfOpenedPositionY())
    else
        self:setPositionY(0)
        self.m_subitemNode:setVisible(false)
    end

    self:setDataExtend()
end


--[[
    * 用于扩展初始化
    * 参数：
        * real_idx      -- Cell所属下标，从 1 开始
        * cell_data     -- Cell对应的数据
        * parent_view   -- Cell所属的 TableViewWithSubitem，用于获取数据

    * 重载（可选）
]]
function TableViewCellWithSubitem:initViewExtend(real_idx, cell_data, parent_view)

end


--[[
    * 用于扩展刷新显示
    * 重载（可选）
]]
function TableViewCellWithSubitem:setDataExtend()

end


--[[
    * 获取全部子元素数据
    * 返回：
        * 子元素数据数组

    * 重载（可选），默认使用 self.m_cell_data，如有不同，请重载
]]
function TableViewCellWithSubitem:getAllSubitemData()
    return self.m_cell_data
end


--[[
    * 创建子元素
    * 返回：
        * 新创建的子元素

    * 必须重载！！！
]]
function TableViewCellWithSubitem:createSubitem(subdata)
    return nil
end


--[[
    * 用于获取子元素列高
    * 返回：
        * 高度

    * 必须重载！！！
]]
function TableViewCellWithSubitem:subitemHeight()
    return 0
end


--[[
    * 用于获取展开后自己的 Y 坐标
    * 参数：
        * index     -- 子元素下标，从 1 开始

    * 返回：
        * Y 坐标

    * 必须重载！！！
]]
function TableViewCellWithSubitem:getSelfOpenedPositionY(index)
    return 0
end


--[[
    * 用于获取展开后子元素位置
    * 参数：
        * index     -- 子元素下标，从 1 开始

    * 返回：
        * 位置坐标，cc.p

    * 必须重载！！！
]]
function TableViewCellWithSubitem:getSubitemOpenedPosition(index)
    return cc.p(0, 0)
end


function TableViewCellWithSubitem:onEnter()

end


function TableViewCellWithSubitem:onExit()

end

return TableViewCellWithSubitem
