--[[
    AlliancePropertyBuildCell
    联盟属性总览Cell - 按属性加成分类
]]

local TableViewCellWithSubitem = Drequire("game.utility.TableViewCellWithSubitem")
local AlliancePropertyBuildCell = class("AlliancePropertyBuildCell", TableViewCellWithSubitem)


function AlliancePropertyBuildCell:create(real_idx, cellInfo, parent_view)
    local view = AlliancePropertyBuildCell.new()
    Drequire("game.RoleInfo.RoleMilitaryInfoCell_ui"):create(view)
    if view:initView(real_idx, cellInfo, parent_view) then
        return view
    end
    return false
end

function AlliancePropertyBuildCell:onClickGotoBtn()
    -- self.m_data.task_go_type 跳转类型
    PopupViewController:call("removeAllPopupView")
    CCCommonUtilsForLua.jumpToTarget(self.m_cell_data.task_go_type, self.m_cell_data.task_go)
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
    tolua.cast(self.ui.m_progress, "cc.ProgressTimer")
    self.arrowSprite = CCLoadSprite:call("createScale9Sprite","BG_tanchukuangjiantou.png")
    self.arrowSprite:setScale(0.6)
    self.arrowSprite:setRotation(180)
    self.arrowSprite:setPosition(cc.p(320, -5))
    self.arrowSprite:setVisible(false)
    self.bgSprite = CCLoadSprite:call("createScale9Sprite","BG_tanchukuang02.png")
    self.bgSprite:setPosition(cc.p(320, 0))
    self.bgSprite:setVisible(false)
    self:addChild(self.bgSprite)
    self:addChild(self.arrowSprite)
end


--[[
    * 用于扩展刷新显示
    * 重载（可选）
]]
function TableViewCellWithSubitem:setDataExtend()
    self.ui.m_nameTitle:setString(getLang(self.m_cell_data.type_name))
    self.ui.m_nameTitle:setVisible(true)
    self.ui.m_barNode:setVisible(false)
    self.ui.m_nameTxt:setVisible(false)
    local state = self.m_view.m_open_state[self.m_idx]
    if state == 1 then
        local subitemHeight = self:subitemHeight()
        self.ui.m_sprArrow:setRotation(90)
        self.bgSprite:setContentSize(cc.size(580, subitemHeight * (#self.m_cell_data.data) + 20))
        self.bgSprite:setPositionY((-65 -subitemHeight * (#self.m_cell_data.data) + 20)/2)
        self.bgSprite:setVisible(true)
        self.arrowSprite:setVisible(true)
    else
        self.ui.m_sprArrow:setRotation(0)
        self.bgSprite:setVisible(false)
        self.arrowSprite:setVisible(false)
    end
end

--[[
    * 获取全部子元素数据
    * 返回：
        * 子元素数据数组

    * 重载（可选），默认使用 self.m_cell_data，如有不同，请重载
]]
function AlliancePropertyBuildCell:getAllSubitemData()
    return self.m_cell_data.data
end

--[[
    * 创建子元素
    * 返回：
        * 新创建的子元素

    * 必须重载！！！
]]
function AlliancePropertyBuildCell:createSubitem(subdata)
    return Drequire("game.alliance.AlliancePropertyBuildSubitemCell"):create(subdata)
end


--[[
    * 用于获取子元素列高
    * 返回：
        * 高度

    * 必须重载！！！
]]
function AlliancePropertyBuildCell:subitemHeight()
    return 50
end


--[[
    * 用于获取展开后自己的 Y 坐标
    * 参数：
        * index     -- 子元素下标，从 1 开始

    * 返回：
        * Y 坐标

    * 必须重载！！！
]]
function AlliancePropertyBuildCell:getSelfOpenedPositionY(index)
    return 25 + self:subitemHeight() * (#self.m_cell_data.data) + 20
end


--[[
    * 用于获取展开后子元素位置
    * 参数：
        * index     -- 子元素下标，从 1 开始

    * 返回：
        * 位置坐标，cc.p

    * 必须重载！！！
]]
function AlliancePropertyBuildCell:getSubitemOpenedPosition(index)
    return cc.p(35, -25 - self:subitemHeight() * index)
end


return AlliancePropertyBuildCell