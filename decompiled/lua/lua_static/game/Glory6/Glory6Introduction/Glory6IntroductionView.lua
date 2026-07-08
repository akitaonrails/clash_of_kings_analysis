local Glory6IntroductionView = class("Glory6IntroductionView", 
	function() 
		return PopupBaseView:create() 
	end
)
Glory6IntroductionView.__index = Glory6IntroductionView

local Glory6IntroCell = class("Glory6IntroCell", 
	function() 
		return cc.TableViewCell:create() 
	end
)
Glory6IntroCell.__index = Glory6IntroCell 

function Glory6IntroductionView:create(params)
	-- body
	local view = Glory6IntroductionView.new()
    Drequire("game.Glory6.Glory6Introduction.Glory6IntroductionView_ui"):create(view, 1)
	if view:initView(params) then
		return view
	end
end

function Glory6IntroductionView:initView(params)
	CCLoadSprite:call("loadDynamicResourceByName", "glory6_ext")
	registerTouchHandler(self)
	self:call("setTouchEnabled", true)
	--标记玩家已经进入过该界面
	CCUserDefault:sharedUserDefault():setStringForKey("p6_introduce", "opened")
	
	-- local luaPath = "game.Glory6.Glory6Introduction.Glory6Introduce4"
	-- package.loaded[luaPath] = nil
	-- local introNode = require(luaPath):create("107010")
	-- self.ui.m_scrollNode:addChild(introNode)

	local function createFunc(index)
	 	Dprint("createFunc", index)
        return Glory6IntroCell.new():create(index + 1)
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
        -- cellTouchedEvent = cellTouchedEvent,
        cellNum     = 2,
        cellSize    = cc.size(480, 600),
    })

    self.ui.m_scrollNode:addChild(self.m_tableViewList)

 -- 	local bg
 -- 	if (CCLoadSprite:call("loadDynamicResourceByName", "glory6_ext")) then
	-- 	bg = CCLoadSprite:call("createSprite", "gloryIntroduction.png")
	-- elseif (CCLoadSprite:call("loadDynamicResourceByName", "manual")) then
	-- 	bg = CCLoadSprite:call("createSprite", "manual_figure.png")
	-- else
	-- 	CCLoadSprite:call("doResourceByGeneralIndex", 102)
	-- 	bg = CCLoadSprite:call("createSprite", "laoguowang_guowang_.png")
	-- end
	-- self.ui.m_scrollNode:addChild(bg)
	-- bg:setPosition(240, 270)


 --    local titleLbl = cc.Label:create()
 --    self.ui.m_scrollNode:addChild(titleLbl)
 --    titleLbl:setSystemFontSize(36)
 --    titleLbl:setAnchorPoint(ccp(0.5, 0.5))
 --    titleLbl:setPosition(240, 560)
 --    titleLbl:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
 --    titleLbl:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_CENTER)
 --    titleLbl:setString(getLang("149900"))

	local scaleTo1 = cc.ScaleTo:create(0.5, 0.6)
	local scaleTo2 = cc.ScaleTo:create(0.5, 0.8)
	local seq = cc.Sequence:create(scaleTo1, scaleTo2)
	local arepeat = cc.RepeatForever:create(seq)
	self.ui.m_nextSprite:runAction(arepeat)
	self.ui.m_nextSprite:setRotation(90)

	return true
end

function Glory6IntroductionView:onEnter( ... )
	-- body
end

function Glory6IntroductionView:onExit( ... )
	-- body
end

function Glory6IntroductionView:onTouchBegan(x, y)
	self.m_touchPoint = ccp(x, y)
	return true
end

function Glory6IntroductionView:onTouchMoved(x, y)
	
end

function Glory6IntroductionView:onTouchEnded(x, y)
	local distance = ccpDistance(self.m_touchPoint, ccp(x, y))
	if (distance < 20 and not isTouchInside(self.ui.m_nodeBG, x, y)) then
		PopupViewController:call("removePopupView", self)
	end
end

function Glory6IntroductionView:onNextBtnClick()
	-- self.ui.m_scrollNode:removeAllChildren()
	-- local luaPath = "game.Glory6.Glory6Introduction.Glory6Introduce2"
	-- package.loaded[luaPath] = nil
	-- local introNode = require(luaPath):create()
	-- self.ui.m_scrollNode:addChild(introNode)
	self.m_tableViewList:moveNextCell(1, false)
end

--------------------------------Glory6IntroCell--------------------------------
function Glory6IntroCell:create(index)
	local node = Glory6IntroCell.new()
	if (index == 1) then
		
		local bg = nil
		if (CCLoadSprite:call("loadDynamicResourceByName", "glory6_ext")) then
			bg = CCLoadSprite:call("createSprite", "gloryIntroduction.png")
		elseif (CCLoadSprite:call("loadDynamicResourceByName", "manual")) then
			bg = CCLoadSprite:call("createSprite", "manual_figure.png")
		else
			CCLoadSprite:call("doResourceByGeneralIndex", 102)
			bg = CCLoadSprite:call("createSprite", "laoguowang_guowang_.png")
		end
		node:addChild(bg)
		bg:setPosition(240, 300)

		local titleLbl = cc.Label:create()
	    node:addChild(titleLbl)
	    titleLbl:setSystemFontSize(36)
	    titleLbl:setAnchorPoint(ccp(0.5, 0.5))
	    titleLbl:setPosition(240, 560)
	    titleLbl:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
	    titleLbl:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_CENTER)
	    titleLbl:setString(getLang("149900"))
	    titleLbl:setColor(cc.c3b(58, 38, 10))
	else
		local luaPath = "game.Glory6.Glory6Introduction.Glory6Introduce2"
		package.loaded[luaPath] = nil
		local introNode = require(luaPath):create()
		node:addChild(introNode)
		introNode:setTag(666)
	end

	return node
end

--------------------------------Glory6IntroCell--------------------------------
return Glory6IntroductionView
 