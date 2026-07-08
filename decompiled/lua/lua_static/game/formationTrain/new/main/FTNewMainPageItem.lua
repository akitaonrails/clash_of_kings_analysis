-- @Author: yanwei
-- @Date:   2020-11-24 15:07:20
-- @Last Modified by:   haoyanwei
-- @Last Modified time: 2021-01-11 17:55:41
-- 阵法页Item
local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
local FTNewMainPageItem = class('FTNewMainPageItem', CCTableViewCell)

function FTNewMainPageItem:create( ... )
	local view = FTNewMainPageItem.new()
	CCBLoadFile('FTNewMainPageItem', view)
	if view:initView() then
		return view
	end
end

function FTNewMainPageItem:initView( ... )
	local function onTouchItems(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBeganCell(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMovedCell(x, y)  
        else  
            return self:onTouchEndedCell(x, y)  
        end
	end
	self.m_touchLayer:setTouchEnabled(true)
    self.m_touchLayer:registerScriptTouchHandler(onTouchItems)
	self.m_touchLayer:setSwallowsTouches(false)
	local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
    self.control = FormationTrainCtr:getInstance()
    self.bagModel = self.control:getBagModel()
    self.m_rename:setSwallowsTouches(false)
	return true
end

function FTNewMainPageItem:refreshCell(info , idx, selectPage)
	self.idx = idx
	self.info = info
	self.m_bg:setVisible(idx%2 == 1)
	self:setSelected(selectPage == idx+1)
	if info then
		self.m_rename:setVisible(true)
		self.m_sprLock:setVisible(false)
		self.m_lblName:setString(self.bagModel:getPageNameByIdx(idx+1,true))
	else
		self.m_rename:setVisible(false)
		self.m_sprLock:setVisible(true)
		self.m_lblName:setString(getLang('5000013'))--5000013=解锁
	end
	self:onDefence()
end

function FTNewMainPageItem:setSelected( isSelect )
	-- 选中
	self.m_bg:setVisible(isSelect)
end

function FTNewMainPageItem:onClickRename(  )
	-- 重命名
	local FTPageRename = Drequire('game.formationTrain.main.FTPageRename')
	local view = FTPageRename:create(self.idx+1, self.m_lblName:getString(),function ( pageIdx )
		if pageIdx == self.idx+1 then
			self.m_lblName:setString(self.bagModel:getPageNameByIdx(self.idx+1,true))
		end
	end)
	PopupViewController:addPopupView(view)
end

function FTNewMainPageItem:onTouchBeganCell( x,y )
	self.m_touchBegin = cc.p(x, y)
	if not isTouchInside(self.m_touchLayer,x,y) then
		return false
	end
    return true
end

function FTNewMainPageItem:onTouchMovedCell( x,y )
	
end

function FTNewMainPageItem:onTouchEndedCell( x,y )
	if type(x) == "table" then
		return
	end
	if math.abs(self.m_touchBegin.x-x)<=20 and math.abs(self.m_touchBegin.y-y)<=20 then
		self:onCellTouched()
	end
end

function FTNewMainPageItem:onCellTouched( ... )
	if self.info then
		self:setcellTouched()
	else
		self:onClickUnlock()
	end
end

function FTNewMainPageItem:onClickUnlock(  )
    -- 解锁更多
    local cost = self.bagModel:getPageUnLockCost()
    if cost then
        local function doUnlock(  )
            -- 点击解锁
            local cmdManager = self.control:getCmdManager()
            cmdManager:reqFormationTrainNewPage()
        end
        local yesfunc = cc.CallFunc:create(function() doUnlock() end)
        cost = tonumber(cost)
        YesNoDialog:call("showResCost", getLang("9711866", cost), yesfunc, getLang("9711867"), false, cost, WorldResourceType.Gold)
    else
    end
end

function FTNewMainPageItem:setcellTouched( ... )
	-- 触摸
	self:setSelected(true)
	gNotifierCenter:trigger(Events.FTMainSelectPage, self.idx+1)
end

function FTNewMainPageItem:onDefence()
	-- 设置守城
	self.m_sprFlag:setVisible(false)
	local pageInfo = self.bagModel:getPageByIdx(self.idx+1)
	if pageInfo and tonumber(pageInfo.defence) == 1 then
		self.m_sprFlag:setVisible(true)
	end
end

function FTNewMainPageItem:onEnter(  )
	gNotifierCenter:listen(Events.FormationTrainDefence, self.onDefence, self)
end

function FTNewMainPageItem:onExit(  )
	gNotifierCenter:ignoreScope(self)
end

return FTNewMainPageItem