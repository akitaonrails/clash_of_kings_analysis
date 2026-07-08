--[[
    RoleMilitaryInfoCell
    领主详情-军事能力-元素
]]

local itemCellH1 = 50

local RoleMilitaryInfoCell = class("RoleMilitaryInfoCell", function()
    return cc.Layer:create()
end)
function RoleMilitaryInfoCell:create(real_idx, cellInfo, parent_view)
    local view = RoleMilitaryInfoCell.new()
    Drequire("game.RoleInfo.RoleMilitaryInfoCell_ui"):create(view)
    if view:initView(real_idx, cellInfo, parent_view) then
        return view
    end
    return false
end

function RoleMilitaryInfoCell:ctor()

end

function RoleMilitaryInfoCell:initView(real_idx, cellInfo, parent_view)
    tolua.cast(self.ui.m_progress, "cc.ProgressTimer")
    self.gridNode = cc.Node:create()
    self.arrowSprite = CCLoadSprite:call("createScale9Sprite","BG_tanchukuangjiantou.png")
    self.arrowSprite:setScale(0.6)
    self.arrowSprite:setRotation(180)
    self.arrowSprite:setPosition(cc.p(320, -5))
    self.arrowSprite:setVisible(false)
    self.bgSprite = CCLoadSprite:call("createScale9Sprite","BG_tanchukuang02.png")
    self.bgSprite:setPosition(cc.p(320, 0))
    self.bgSprite:setVisible(false)
    self:addChild(self.bgSprite)
    self:addChild(self.gridNode)
    self:addChild(self.arrowSprite)

	self.gridNodeTable = {}

    self.touchEnable = true

    self:setData(real_idx, cellInfo, parent_view)
    return true
end

function RoleMilitaryInfoCell:setData(idx, cellInfo, parent_view)
    self.m_idx = idx
    self.m_cellInfo = cellInfo
    self.m_view = parent_view

    self.ui.m_nameTxt:setString(getLang(self.m_cellInfo.effort_name))
    self.ui.m_dataTxt:setString(string.format("%.1f%%/%.1f%%", self.m_cellInfo.sum_cur, self.m_cellInfo.sum_max))
    self.ui.m_progress:setPercentage(self.m_cellInfo.sum_cur/self.m_cellInfo.sum_max*100)

    if self.m_view.m_open_state[idx] then
		local state = self.m_view.m_open_state[idx]
		if state == 1 then
			self.ui.m_sprArrow:setRotation(90)
			self:setPositionY(itemCellH1 * #self.m_cellInfo.data)
			self.gridNode:setVisible(true)
			for i, v in ipairs(self.m_cellInfo.data) do
				local grid = self.gridNodeTable[i]
				if grid == nil then
					grid =  Drequire("game.RoleInfo.RoleMilitaryInfoSubitemCell"):create(v)
					self.gridNodeTable[i] = grid
					self.gridNode:addChild(grid)
				else
					grid:setData(v)
				end
				local pos = cc.p(35, -25 - itemCellH1 * i)
				grid:setPosition(pos)
			end
			for i, v in ipairs(self.gridNodeTable) do
				self.gridNodeTable[i]:setVisible(i <= #self.m_cellInfo.data)
            end
            self.bgSprite:setContentSize(cc.size(580, itemCellH1 * (#self.m_cellInfo.data) + 20))
            self.bgSprite:setPositionY((-65 -itemCellH1 * (#self.m_cellInfo.data) + 20)/2)
            self.bgSprite:setVisible(true)
            self.arrowSprite:setVisible(true)
            self:setPositionY(25 + itemCellH1 * (#self.m_cellInfo.data) + 20)
        else
			self.ui.m_sprArrow:setRotation(0)
			self:setPositionY(0)
			-- self.gridNode:removeAllChildren()
            self.gridNode:setVisible(false)
            self:setPositionY(0)
            self.bgSprite:setVisible(false)
            self.arrowSprite:setVisible(false)
        end
    else
        self.ui.m_sprArrow:setRotation(0)
        self:setPositionY(0)
        -- self.gridNode:removeAllChildren()
        self.gridNode:setVisible(false)
        self:setPositionY(0)
        self.bgSprite:setVisible(false)
        self.arrowSprite:setVisible(false)
	end
end

function RoleMilitaryInfoCell:onEnter()

end

function RoleMilitaryInfoCell:onExit()

end

return RoleMilitaryInfoCell
