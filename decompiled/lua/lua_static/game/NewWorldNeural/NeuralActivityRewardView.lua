--战技书 出征 选择阵法 战技书
local Utils = Drequire('game.formationTrain.utils.Utils')
local NeuralActivityRewardView = class('NeuralActivityRewardView', function ( )
    return PopupBaseView:create()
end)

local iconCellWidth = 80

--- 内层奖励网格滚动时临时关掉外层列表触摸，避免父子纵向 TableView 同时滑动
local kInnerGridOuterListRecoverTag = 91357201

local NeuralActivityController = require("game.NewWorldNeural.NeuralActivityController").getInstance()
local NeuralActivityRewardCell = class("NeuralActivityRewardCell", cc.Layer)

local function applyNeutralOpSpriteByPicName(spr, pic)
    if not spr or not pic or pic == "" then
        return
    end
    CCLoadSprite:call("loadDynamicResourceByName", "NeutralOp_face")
    local fileName = pic
    if not string.find(fileName, "%.png$") then
        fileName = fileName .. ".png"
    end
    local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame(fileName)
    if frame then
        spr:setSpriteFrame(frame)
        return
    end
    local sf = CCLoadSprite:call("getSF", fileName)
    if sf then
        spr:setSpriteFrame(sf)
    end
end

function NeuralActivityRewardView:create()
    local view = NeuralActivityRewardView.new()
    Drequire("game.NewWorldNeural.NeuralActivityRewardView_ui"):create(view,0)
    if view:initView(bookUuid,dict,heroId) then
        return view
    end
end

function NeuralActivityRewardView:initView()
	self:registerTouchFuncs()
	self.ui.m_titleLabel:setString(getLang("53169835"))
	self:setScrollableDescText(getLang("53169836"))

	self.rewardInfo = {}
	self:updateView()
    return true
end

function NeuralActivityRewardView:setScrollableDescText(text)
	local label = self.ui and self.ui.m_pLabelTTF2
	if not label or not label.getParent or not label.getContentSize then
		return
	end
	text = tostring(text or "")
	if self.m_descScrollView then
		self.m_descScrollView:removeFromParent()
		self.m_descScrollView = nil
		self.m_descLabel = nil
	end

	local parent = label:getParent()
	local viewSize = label.getDimensions and label:getDimensions() or label:getContentSize()
	local contentSize = label:getContentSize()
	local vw = viewSize.width > 0 and viewSize.width or contentSize.width
	local vh = viewSize.height > 0 and viewSize.height or contentSize.height
	if not parent or vw < 1 then
		return
	end
	if vh < 1 then
		vh = 80
	end

	local anchor = label:getAnchorPoint()
	local posX, posY = label:getPosition()
	local zOrder = label:getLocalZOrder()
	local color = label.getColor and label:getColor()
	local fontName = label.getFontName and label:getFontName() or "Helvetica"
	local fontSize = label.getFontSize and label:getFontSize() or 18

	label:setString("")
	label:setVisible(false)

	local originX = posX - vw * anchor.x
	local originY = posY - vh * anchor.y
	local scroll = cc.ScrollView:create()
	scroll:setViewSize(cc.size(vw, vh))
	scroll:setPosition(cc.p(originX, originY))
	scroll:setAnchorPoint(cc.p(0, 0))
	scroll:ignoreAnchorPointForPosition(true)
	scroll:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	scroll:setClippingToBounds(true)
	scroll:setBounceable(true)
	parent:addChild(scroll, zOrder)

	local descLabel = cc.Label:createWithSystemFont(text, fontName, fontSize, cc.size(vw, 0))
	if color then
		descLabel:setColor(color)
	end
	descLabel:setAnchorPoint(cc.p(0, 1))
	local textHeight = descLabel:getContentSize().height
	local contentHeight = math.max(vh, textHeight)
	local layer = cc.Layer:create()
	layer:setContentSize(cc.size(vw, contentHeight))
	descLabel:setPosition(cc.p(0, contentHeight))
	layer:addChild(descLabel)
	scroll:addChild(layer)
	scroll:setContentSize(cc.size(vw, contentHeight))
	scroll:setContentOffset(cc.p(0, vh - contentHeight))
	scroll:setTouchEnabled(textHeight > vh)
	if scroll.updateInset then
		scroll:updateInset()
	end

	self.m_descScrollView = scroll
	self.m_descLabel = descLabel
end

function NeuralActivityRewardView:updateView()
    self.rewardInfo = NeuralActivityController:getActivityLevelList()
	
	self:initTableView()
end
function NeuralActivityRewardView:playClickSound()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
end

function NeuralActivityRewardView:onCloseButtonClick()
    self:playClickSound()
    self:closeSelf()
end

function NeuralActivityRewardView:initTableView()

    if not self.m_tableView then 
        self.m_tableView = cc.TableView:create(self.ui.m_listNode:getContentSize())
        self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
        self.m_tableView:setDelegate()
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
        self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
        self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
        self.ui.m_listNode:addChild(self.m_tableView)
    end 
	self.m_tableView:reloadData()
end 

function NeuralActivityRewardView:cellSizeForTable(tab, idx)

	return 535,225
end 
function NeuralActivityRewardView:numberOfCellsInTableView(tab)
	return #self.rewardInfo
end 
function NeuralActivityRewardView:tableCellAtIndex(tab, idx)

	if idx >= #self.rewardInfo then return end
    
    local luaIndex  = idx +1 

	local itemData =  self.rewardInfo[luaIndex]

	local cell = tab:dequeueCell()


    --CCCommonUtilsForLua.jumpToTarget(info.gotype,info.go)
     
    local callback = function(info)
      
    end
    
	if not cell then
		cell = NeuralActivityRewardCell:create(callback) --默认为0
	end

	cell:setScrollCoordinator(self)
	cell:setRewardTouchParentNode(self.ui.m_listNode)
	cell:refreshCell(itemData)

	return cell

end 

function NeuralActivityRewardView:pauseOuterListForInnerGridScroll()
	if not self.m_tableView then
		return
	end
	self.m_tableView:setTouchEnabled(false)
	self:stopActionByTag(kInnerGridOuterListRecoverTag)
	local seq = cc.Sequence:create(
		cc.DelayTime:create(0.15),
		cc.CallFunc:create(function()
			if self.m_tableView then
				self.m_tableView:setTouchEnabled(true)
			end
		end)
	)
	seq:setTag(kInnerGridOuterListRecoverTag)
	self:runAction(seq)
end


function NeuralActivityRewardView:onTouchBegan( x,y )
    self.touchType = 0
    self.m_touchMovedFar = false
    self.m_touchStartPt = cc.p(x, y)
    if isTouchInside(self.ui.m_touchLayer, x, y) then
        self.touchType = 1
    end
    local list = self.ui.m_listNode
    if list and isTouchInside(list, x, y) then
        self.touchType = 1
    end
    return true
end

function NeuralActivityRewardView:onTouchMoved(x, y)
    if not self.m_touchStartPt then
        return
    end
    local dis = 10
    if CCCommonUtilsForLua:call("isIosAndroidPad") then
        dis = 20
    end
    if cc.pGetDistance(self.m_touchStartPt, cc.p(x, y)) > dis then
        self.m_touchMovedFar = true
    end
end

function NeuralActivityRewardView:onTouchEnded( x,y )
    if self.m_touchMovedFar then
        return
    end
    if not isTouchInside(self.ui.m_touchLayer, x, y) and self.touchType ~= 1 then
        self:onClickBack()
    end
end

function NeuralActivityRewardView:onClickBack(  )
    self:call("closeSelf")
end


function NeuralActivityRewardView:onEnter( ... )
	-- body
	
end


function NeuralActivityRewardView:onExit( ... )
	self:stopActionByTag(kInnerGridOuterListRecoverTag)
	if self.m_tableView then
		self.m_tableView:setTouchEnabled(true)
	end
end


function NeuralActivityRewardCell:create(owner)
    local view = NeuralActivityRewardCell.new()
    utils.getExtendClass( "Template_ui" ):create(view,"NeuralActivityRewardCell.ccbi",0,nil,true,nil)

    if view:initView(owner) then
        return view
    end
end

function NeuralActivityRewardCell:initView(owner)

	self.m_owner = owner
	self.m_scrollCoordinator = nil

    local function onNodeEvent( event )
		if event == "enter" then
			self:onEnter()
	    elseif event == "exit" then
	    	self:onExit()
	    end
	end
	self:registerScriptHandler(onNodeEvent)
    
	self.m_rewardData =  {}
	self.m_gridView = Utils.createMultiColTableView({parent = self.ui.m_nodeGrid, owner = self})
	if self.m_gridView and self.m_gridView.setSwallowsTouches then
		self.m_gridView:setSwallowsTouches(true)
	end
	-- self.startTouchPt = cc.p(0, 0)
	-- self.touchLayer = cc.Layer:create()
    -- local function touchHandle( eventType, x, y )
    --     if eventType == "began" then
    --         return self:onTouchBegan(x, y)
    --     elseif eventType == "moved" then
    --     else
    --         self:onTouchEnded(x, y)
    --     end
    -- end
    -- self.touchLayer:registerScriptTouchHandler(touchHandle)
    -- self.touchLayer:setTouchEnabled(true)
    -- self.touchLayer:setSwallowsTouches(false)
    -- self:addChild(self.touchLayer)

    return true
end 

function NeuralActivityRewardCell:setScrollCoordinator(coordinator)
	self.m_scrollCoordinator = coordinator
end

function NeuralActivityRewardCell:setRewardTouchParentNode(parentNode)
	self.m_rewardTouchParentNode = parentNode
end

--- 由 Utils.createMultiColTableView + TableViewMultiCol 转发（delegate.scrollViewDidScroll）
function NeuralActivityRewardCell:scrollViewDidGrid(view)
	if self.m_scrollCoordinator and self.m_scrollCoordinator.pauseOuterListForInnerGridScroll then
		self.m_scrollCoordinator:pauseOuterListForInnerGridScroll()
	end
end

--- 内层奖励网格无需纵向滚动时关掉触摸，竖滑交给外层 m_tableView（可视区已装下全部格子）
function NeuralActivityRewardCell:syncInnerGridTouchByContent()
	if not self.m_gridView or not self.m_gridView.hasVerticalScrollRange then
		return
	end
	local needInnerScroll = self.m_gridView:hasVerticalScrollRange()
	self.m_gridView:setTouchEnabled(needInnerScroll)
	if self.m_gridView.setSwallowsTouches then
		self.m_gridView:setSwallowsTouches(needInnerScroll)
	end
end

function NeuralActivityRewardCell:gridAtIndex(tab, idx)
	local dataIdx = idx+1
	if dataIdx>#self.m_rewardData then
		return
	end
	local cell = tab:dequeueGrid()
	if not cell then
		cell =Drequire("game.FestivalActivities.FestivalActivitiesRewardCell"):create()
	end
	local rewardData = self.m_rewardData[dataIdx]
	if self.m_rewardTouchParentNode then
		rewardData = clone(rewardData)
		rewardData.parentNode = self.m_rewardTouchParentNode
	end
	cell:refreshCell(rewardData)
	return cell
end


function NeuralActivityRewardCell:numberOfCellsInTableView(tab)
	return math.ceil(#self.m_rewardData / 4)
end

function NeuralActivityRewardCell:numberOfGridsInCell(tab)
	return 4
end


function NeuralActivityRewardCell:gridSizeForTable(tab, idx)
	return iconCellWidth , iconCellWidth
end

function NeuralActivityRewardCell:refreshCell(parmas)
    self.parmas = parmas
    local spr = self.ui and self.ui.m_pSpritePic
    if not spr then
        return
    end
    local pic = parmas and parmas.levelPic
    applyNeutralOpSpriteByPicName(spr, pic)

    self.ui.m_pLabelName:setString( getLang(parmas.levelName) )
    self:updateTableVew()
end

function NeuralActivityRewardCell:updateTableVew()
	local rwd = GlobalData:call("getCachedRewardData", self.parmas.reward)
	 local rwdData = arrayToLuaTable(rwd)
	 if #rwdData == 0 then
		  GlobalData:call("shared"):call("requestMultiRewardData", {self.parmas.reward})
		 return
	 end 

	 self.m_rewardData = rwdData
	 self.m_gridView:reloadData()
	 performWithDelay(self, function()
	 	if self.syncInnerGridTouchByContent then
	 		self:syncInnerGridTouchByContent()
	 	end
	 end, 0)
end 
--  local rwd = GlobalData:call("getCachedRewardData", id)
--             local rwdData = arrayToLuaTable(rwd)

function NeuralActivityRewardCell:onEnter()
	 registerScriptObserver(self, self.updateTableVew, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
end 

function NeuralActivityRewardCell:onExit()
     unregisterScriptObserver(self, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
end 

return NeuralActivityRewardView