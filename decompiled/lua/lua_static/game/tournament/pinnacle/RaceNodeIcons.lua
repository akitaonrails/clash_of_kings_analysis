-- @Author: yanwei
-- @Date: 2021-03-01 15:43:35
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-03-01 15:43:35
-- 竞技场菜单
local RaceNodeIcons = class('RaceNodeIcons', cc.Node)
local BtnPosition = {
	{ccp(0, -54)},
	{ccp(-70, -42), ccp(70, -42)}
}
function RaceNodeIcons:create()
	CCLoadSprite:call("loadDynamicResourceByName", "PinnacleArena_face")
    local node = RaceNodeIcons.new()
    CCBLoadFile('RaceNodeIcons', node)
    node:initView()
    return node
end

function RaceNodeIcons:initView()
	self.tournamentctl = require("game.tournament.TournamentController").getInstance()
	self.pinnacleCtr = PinnacleControllerInst
	local num = 0
	self.m_nameLabel:setString(getLang("52045038"))--52045038=竞技场
	local nodeConfig = {
		{
			open = self.pinnacleCtr:isOpen(),
			dialog = "52045037", --52045037=巅峰竞技场
		},
		{
			open = self.tournamentctl:isOpen(),
			dialog = "52045036", -- 52045036=皇家角斗场
		}
	}
	local visibleNode = {}
	for i,v in ipairs(nodeConfig) do
		local node = self['m_btn'..i..'Node']
		node:setVisible(v.open)
		self['m_name'..i]:setString(getLang(v.dialog))
		if v.open then
			table.insert(visibleNode, node)
			num = num+1
		end
	end
	local btnPosition = BtnPosition[num]
	for i,v in ipairs(visibleNode) do
		v:setPosition(btnPosition[i])
	end
    
    self:addTouchLayer()
end

function RaceNodeIcons:addTouchLayer()
    self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y) 
        elseif eventType == "moved" then
        	return self:onTouchMoved(x,y)
        else     
            return self:onTouchEnded(x, y)  
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
    self.touchLayer:setSwallowsTouches(false)
    
--     self.m_btn1:setSwallowsTouches(false)
--     self.m_btn2:setSwallowsTouches(false)
end

function RaceNodeIcons:closeSelf( )
	self:removeFromParent()
end

function RaceNodeIcons:onTouchBegan(x, y)
	if isTouchInside(self.m_touchNode,x,y) then
		self.onTouch = true
	else
		self.onTouch = false
	end

	return true
end

function RaceNodeIcons:onTouchMoved(x, y)
	
end

function RaceNodeIcons:onTouchEnded(x, y)
	if not self.onTouch then
		self:closeSelf()
	end
end

-- 巅峰竞技场
function RaceNodeIcons:onBtn1Click(pSender, event)
	PinnacleControllerInst:openLadder()
    self:closeSelf()
end

-- 皇家竞技场
function RaceNodeIcons:onBtn2Click(pSender, event)
    self.tournamentctl:openLadder()
    self:closeSelf()
end

return RaceNodeIcons