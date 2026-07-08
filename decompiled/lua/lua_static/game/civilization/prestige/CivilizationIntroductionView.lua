local CivilizationIntroductionView = class("CivilizationIntroductionView", 
	function() 
		return PopupBaseView:create() 
	end
)
CivilizationIntroductionView.__index = CivilizationIntroductionView

local CivilizationIntroductionCell = class("CivilizationIntroductionCell", 
	function() 
		return cc.TableViewCell:create() 
	end
)
CivilizationIntroductionCell.__index = CivilizationIntroductionCell 

function CivilizationIntroductionView:create(params)
	local view = CivilizationIntroductionView.new()
    Drequire("game.civilization.prestige.CivilizationIntroductionView_ui"):create(view, 1)
	if view:initView(params) then
		return view
	end
end

function CivilizationIntroductionView:initView(params)
	CCLoadSprite:call("loadDynamicResourceByName", "glory6_ext")
	CCLoadSprite:call("loadDynamicResourceByName", "glory6")
	registerTouchHandler(self)
	self:call("setTouchEnabled", true)
	local function createFunc(index)
	 	Dprint("createFunc", index)
        return CivilizationIntroductionCell.new():create(index + 1)
    end
    local function refreshFunc(cell, index)
    end
    local function cellMoveEvent(cell, index)
    	Dprint("cellMoveEvent index", index)
    	if (index == 1) then
			self.ui.m_nextBtn:stopAllActions()
			self.ui.m_nextBtn:removeFromParent()
			self.ui.m_nextSprite:removeFromParent()
			self.m_tableViewList:setTableTouchEnabled(false)
			local cell = self.m_tableViewList:cellAtIndex(2)
			local node = cell:getChildByTag(666)
			if node then
				node:retain()
				node:removeFromParent()
				self.ui.m_scrollNode:addChild(node)
				node:release()
			end
		end
    end
    local function cellTouchedEvent(cell, index)
    end
    self.m_tableViewList = require("game.utility.TableViewCircle").new({
    	size = cc.size(480, 600),
        direction   = kCCScrollViewDirectionVertical,
        createFunc  = createFunc,
        refreshFunc = refreshFunc,
        cellMoveEvent = cellMoveEvent,
        cellNum     = 2,
        cellSize    = cc.size(480, 600),
    })
    self.ui.m_scrollNode:addChild(self.m_tableViewList)
	local scaleTo1 = cc.ScaleTo:create(0.5, 0.6)
	local scaleTo2 = cc.ScaleTo:create(0.5, 0.8)
	local seq = cc.Sequence:create(scaleTo1, scaleTo2)
	local arepeat = cc.RepeatForever:create(seq)
	self.ui.m_nextSprite:runAction(arepeat)
	self.ui.m_nextSprite:setRotation(90)
	return true
end

function CivilizationIntroductionView:onEnter( ... )
end

function CivilizationIntroductionView:onExit( ... )
end

function CivilizationIntroductionView:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)
	return true
end

function CivilizationIntroductionView:onTouchMoved(x, y)
end

function CivilizationIntroductionView:onTouchEnded(x, y)
	local distance = ccpDistance(self.m_touchPoint, ccp(x, y))
	if (distance < 20 and not isTouchInside(self.ui.m_nodeBG, x, y)) then
		PopupViewController:call("removePopupView", self)
	end
end

function CivilizationIntroductionView:onNextBtnClick()
	self.m_tableViewList:moveNextCell(1, false)
end

--------------------------------CivilizationIntroductionCell--------------------------------
function CivilizationIntroductionCell:create(index)
	local node = CivilizationIntroductionCell.new()
	if (index == 1) then
		local bg = nil
		if (CCLoadSprite:call("loadDynamicResourceByName", "race_base")) and CCLoadSprite:call("loadDynamicResourceByName", "race_base2") then
			bg = CCLoadSprite:call("createSprite", "civilizationKings.png")
			bg:setPosition(240, 240)
		elseif (CCLoadSprite:call("loadDynamicResourceByName", "manual")) then
			bg = CCLoadSprite:call("createSprite", "manual_figure.png")
			bg:setPosition(240, 300)
		else
			CCLoadSprite:call("doResourceByGeneralIndex", 102)
			bg = CCLoadSprite:call("createSprite", "laoguowang_guowang_.png")
			bg:setPosition(240, 300)
		end
		node:addChild(bg)
		local titleLbl = cc.Label:create()
	    node:addChild(titleLbl)
	    titleLbl:setSystemFontSize(36)
	    titleLbl:setAnchorPoint(ccp(0.5, 0.5))
	    titleLbl:setPosition(240, 560)
	    titleLbl:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
	    titleLbl:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_CENTER)
	    titleLbl:setString(getLang("5530100"))
	    titleLbl:setColor(cc.c3b(58, 38, 10))
	else
		local luaPath = "game.civilization.prestige.CivilizationIntroduce2"
		package.loaded[luaPath] = nil
		local introNode = require(luaPath):create()
		node:addChild(introNode)
		introNode:setTag(666)
	end
	return node
end
--------------------------------CivilizationIntroductionCell--------------------------------
return CivilizationIntroductionView
 