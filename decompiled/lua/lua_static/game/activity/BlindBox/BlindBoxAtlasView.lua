--盲盒活动 图鉴界面
local BlindBoxAtlasView = class("BlindBoxAtlasView", function( )
	  return PopupBaseView:create()
end)

function  BlindBoxAtlasView:ctor()
   self.ctrl = require("game.activity.BlindBox.BlindBoxCtl").getInstance()
   self.status = {}
end

function BlindBoxAtlasView:create(uid,isDisplay)
	local view = BlindBoxAtlasView.new()
	
	Drequire("game.activity.BlindBox.BlindBoxAtlasView_ui"):create(view, 0)
    if view:initNode(uid,isDisplay) then return view end
end

function BlindBoxAtlasView:initNode( uid,isDisplay)
	uid = uid or PlayerInfoController:getUid()
	self:createScrollView()
	self.isDisplay = isDisplay
	local title = isDisplay and "9461735" or "9461742"
	self.ui.m_titleTxt:setString(getLang(title))
    self.ctrl:reqAtlas(uid)
	
	return true
end
function BlindBoxAtlasView:createScrollView()
    self.scrollView = cc.ScrollView:create()
	local viewSize = self.ui.m_nodeScroll:getContentSize()
	viewSize = CCSize(viewSize.width, viewSize.height)
	self.scrollView:setViewSize(viewSize)
	self.scrollView:setPosition(CCPoint(0,0))
	self.scrollView:setScale(1.0)
	self.scrollView:ignoreAnchorPointForPosition(true)
	self.scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.scrollView:setClippingToBounds(true)
	self.scrollView:setBounceable(true)
	self.ui.m_nodeScroll:addChild(self.scrollView)  
end

function BlindBoxAtlasView:refreshUI(ref)
   local tbl = dictToLuaTable(ref)
   local status = {}
   for i,v in ipairs(tbl.rewardPool) do
		status[v.rewardId] = v.isOpen == "1"
	end
	
	if not self.isDisplay then
		self.ui.m_lbDesc:setString(getLang("9461763",tbl.completedNum))
	else
		self.ui.m_lbDesc:setString(getLang("9461736"))
	end
	self.status = status
    self:createItem()
end
function BlindBoxAtlasView:createItem()
	if table.isNilOrEmpty(self.ctrl.commonPool) then
		return
	end
    local viewSize = self.ui.m_nodeScroll:getContentSize()
	local size = cc.size(158,190)
	local line = 3
	local height = math.ceil(#self.ctrl.commonPool / line) * size.height + size.height + 50
	
	for i,v in ipairs(self.ctrl.commonPool) do
		local isGet 
		if not self.isDisplay then
			isGet = self.status[v.rewardId]
		end
		local data = {rewardId = v.rewardId,isGet = isGet,isPic = true}
		local item = Drequire("game.activity.BlindBox.BlindBoxAvatarCell"):create()
		item:refreshCell(data)
		
		self.scrollView:addChild(item)
		local x = (i-1)%line*size.width   
		local y = height-(math.floor((i-1)/line)+1)*size.height
	    item:setPosition(ccp(x,y))
	end
	
	--隐藏款
	if not  table.isNilOrEmpty(self.ctrl.specialPool) then  
		local item = Drequire("game.activity.BlindBox.BlindBoxAvatarCell"):create()
		self.scrollView:addChild(item)
		local specialRewardId = self.ctrl.specialPool[1].rewardId
		local isGet 
		if not self.isDisplay then
			isGet = self.status[specialRewardId]
		end
		item:refreshCell({rewardId = specialRewardId,isGet = isGet,isPic = true})
		item:setPosition(ccp(viewSize.width/2 - size.width/2,0 ))
	end
    local contentSize = cc.size(viewSize.width,height)
	self.scrollView:setContentSize(contentSize)
	self.scrollView:setContentOffset(cc.p(0, viewSize.height - contentSize.height))
    self.scrollView:setTouchEnabled(contentSize.height > viewSize.height)	

	
end
function BlindBoxAtlasView:onEnter( )
    registerScriptObserver(self, self.refreshUI, "BlindBoxAtlas_refresh")
	registerScriptObserver(self, self.createItem, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
end
function BlindBoxAtlasView:onClickClose()
	PopupViewController:call('removePopupView', self)
end
function BlindBoxAtlasView:onExit( )
	unregisterScriptObserver(self, "BlindBoxAtlas_refresh")
	unregisterScriptObserver(self, "MSG_GET_MULTY_REWARD_DETAIL_BACK")
end

function BlindBoxAtlasView:onClickHelp()
	local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("52237452"),{title = getLang("52237451")})
	PopupViewController:addPopupView(view)
end

function BlindBoxAtlasView:createWithTheme(theme)
	local view = BlindBoxAtlasView.new()
	Drequire("game.activity.BlindBox.BlindBoxAtlasNewView_ui"):create(view, 0)
    if view:initNodeWithTheme(theme, index) then return view end
end
function BlindBoxAtlasView:initNodeWithTheme(theme)
    self.m_theme = theme
    self:setStyle(theme)
    self:initNode()
    return true
end
function BlindBoxAtlasView:setStyle(theme)
	local frame = cc.SpriteFrameCache:getInstance():getSpriteFrame("BlindBox_main_tujian_bg_"..theme..".png")
	if not frame  then
		self.ui.m_spBg:setVisible(false)
		for i=1,3 do
			self.ui["m_spOldBg"..i]:setVisible(true)
		end
		return
	end
	self.ui.m_spBg:setSpriteFrame(CCLoadSprite:call("loadResource", "BlindBox_main_tujian_bg_"..theme..".png"))
	for i=1,2 do
		self.ui["m_spScoreLight"..i]:setSpriteFrame(CCLoadSprite:call("loadResource", "BlindBox_main_score_light_"..theme..".png"))
	end
end

return BlindBoxAtlasView
