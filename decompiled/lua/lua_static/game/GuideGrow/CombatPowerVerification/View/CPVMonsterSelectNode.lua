---------------------------------------------------------------------------------------------
-- 模块 : COK - 战力验证 
-- 描述 : 战力验证 难度、类型选择
---------------------------------------------------------------------------------------------
local CPVMonsterSelectNode = class("CPVMonsterSelectNode", cc.TableViewCell)
---------------------------------------------------------------------------------------------
-- ctor -- 构造函数
---------------------------------------------------------------------------------------------
function CPVMonsterSelectNode:ctor()
	utils.getExtendClass( "Template_ui" ):create(self,"CPVMonsterSelectNode.ccbi",0,nil,true,{
    })
    self:init()
end
---------------------------------------------------------------------------------------------
-- init -- 初始化
---------------------------------------------------------------------------------------------
function CPVMonsterSelectNode:init()
    self.mgrIns = CombatPowerVerificationMgr.getInstance()
    self.command = self.mgrIns:getCommand()
    self.query = self.mgrIns:getQuery()
    local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
            return self:onTouchMoved(x, y)
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)
end
---------------------------------------------------------------------------------------------
-- onTouchBegan -- 触摸开始
---------------------------------------------------------------------------------------------
function CPVMonsterSelectNode:onTouchBegan(x, y)
    return true
end
---------------------------------------------------------------------------------------------
-- onTouchMoved -- 触摸移动
---------------------------------------------------------------------------------------------
function CPVMonsterSelectNode:onTouchMoved(x, y)
end
---------------------------------------------------------------------------------------------
-- onTouchEnded -- 触摸结束
---------------------------------------------------------------------------------------------
function CPVMonsterSelectNode:onTouchEnded(x, y)
    if self.m_data.parentNode:isVisible() and touchInside(self.ui.m_touchNode, x, y) then
        if self.m_nodeType == 1 then
            self.command:reqSelectLevel(self.m_idx)
        elseif self.m_nodeType == 2 then
            self.command:reqSelectType(self.m_idx)
        end
    end
end
---------------------------------------------------------------------------------------------
-- refreshNode -- 刷新数据
---------------------------------------------------------------------------------------------
function CPVMonsterSelectNode:refreshNode(node_type, idx, data)
    local uiKey = string.join('', 'CPVMain_SEL_NODE_', node_type, '_', idx)
    LuaScriptGuideController:getInstance():addUI(uiKey, self.ui.m_touchNode)
    self.m_idx = idx
    self.m_data = data
    self.m_nodeType = node_type
    local txt = node_type == 1 and self.query:getSelectLevelDes(idx) or self.query:getSelectTypeDes(idx)
    self.ui.m_selectTxt:setString(txt)
end
---------------------------------------------------------------------------------------------
-- refreshSelect -- 刷新选择
---------------------------------------------------------------------------------------------
function CPVMonsterSelectNode:refreshSelect()
    local selected = false
    if self.m_nodeType == 1 then
        selected = self.query:getSelectLevel() == self.m_idx
    elseif self.m_nodeType == 2 then
        selected = self.query:getSelectType() == self.m_idx
    end
    self.ui.m_selectSpr1:setVisible(selected)
    self.ui.m_selectSpr2:setVisible(not selected)
    local txtColor = selected and cc.c3b(251, 235, 187) or cc.c3b(190, 192, 195)
    self.ui.m_selectTxt:setColor(txtColor)
end
return CPVMonsterSelectNode
