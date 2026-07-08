local ChapterDialogView = class("ChapterDialogView")

ccb["ChapterDialogViewOwner"] = {}

ChapterDialogView.__index = ChapterDialogView
local ChapterDialogView = class("ChapterDialogView", 
	function() 
		return PopupBaseView:create() 
	end
)

function ChapterDialogView:create(chapter_data)
	MyPrint("-------call ChapterStoryView:create -----")

	local view = ChapterDialogView.new()
	require("game.chapter.ChapterDialogView_ui"):create(view,1)
	if view:initView(chapter_data) == true then
		return view
	end
end

function ChapterDialogView:initView(chapter_data)
	self.m_nowid = CCCommonUtilsForLua:getPropById(chapter_data.id ,"talk")
	MyPrint("ChapterDialogView:initView = ",self.m_nowid)
	self:setNowDialog(self.m_nowid)
	
	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)


	self.animationManager = ccb["ChapterDialogViewOwner"]["mAnimationManager"]
	self.animationManager:runAnimationsForSequenceNamed("leftIn")
	return true
end

function ChapterDialogView:onCloseClick(pSender, event)
	self:openTaskView()
	PopupViewController:call("removePopupView", self)
end

function  ChapterDialogView:initReward( task )
	
end

function ChapterDialogView:openTaskView()
	MyPrint("ChapterStoryView:openTaskView")
	local command = require("game.command.ChapterRefreshCommand"):create()
	command:send()
end

function ChapterDialogView:onEnter() 

end

function ChapterDialogView:setNowDialog( dialog_id )
	
	local key = CCCommonUtilsForLua:getPropById(dialog_id,"dialog")
	local pos = CCCommonUtilsForLua:getPropById(dialog_id,"pos")
	local pic_file = CCCommonUtilsForLua:getPropById(dialog_id,"pic")
	self.ui.m_detailLabel:setString(_lang(key))
	local filp = tonumber(CCCommonUtilsForLua:getPropById(dialog_id,"flip"))
	
	local size = cc.Director:getInstance():getIFWinSize()
	MyPrint(" ChapterDialogView:setNowDialog pic ",pic_file)
	local dx = 300
	if tonumber(pos ) == 1 then --left
		local x,y = self.ui.m_leftSprite:getPosition()
		self.ui.m_leftSprite:setSpriteFrame(pic_file .. "")
		self.ui.m_leftSprite:setVisible(true)
		self.ui.m_rightSprite:setVisible(false)
		self.ui.m_leftSprite:setFlippedX(filp == 1)
		self.ui.m_leftSprite:setPositionX(x - dx)
		local moveto =  cc.MoveTo:create(0.5, ccp(x,y));
		self.ui.m_leftSprite:runAction(moveto)
	elseif tonumber(pos) == 2 then
		local x,y = self.ui.m_rightSprite:getPosition()
		self.ui.m_rightSprite:setSpriteFrame(pic_file .. "")
		self.ui.m_rightSprite:setVisible(true)
		self.ui.m_leftSprite:setVisible(false)
		self.ui.m_rightSprite:setFlippedX(filp == 1)
		local moveto =  cc.MoveTo:create(0.5, ccp(x,y));
		self.ui.m_rightSprite:setPositionX(x + dx)
		self.ui.m_rightSprite:runAction(moveto)
	end


end

function ChapterDialogView:onExit()

end

function  ChapterDialogView:onTouchBegan( x,y )
	-- body
	MyPrint("ChapterDialogView:onTouchBegan")
	return true
end

function ChapterDialogView:onTouchEnded( x,y )
	local next_id = CCCommonUtilsForLua:getPropById(self.m_nowid ,"next")
	MyPrint("ChapterDialogView:onTouchEnded next_id = ",next_id)
	self.m_nowid  = next_id
	if tonumber(self.m_nowid) == -1 or self.m_nowid  == nil or self.m_nowid == "" then
		self:openTaskView()
		PopupViewController:call("removePopupView", self)
	else 
		self:setNowDialog(self.m_nowid)
	end
end

function ChapterDialogView:openTaskView(  )
	-- body
	ChapterController:getInstance():openChapterView()
end

return ChapterDialogView
