local ChapterStoryView = class("ChapterStoryView")

ChapterStoryView.__index = ChapterStoryView
local ChapterStoryView = class("ChapterStoryView", 
	function() 
		return PopupBaseView:create() 
	end
)

function ChapterStoryView:create(chapter_id,index)
	local view = ChapterStoryView.new()
	MyPrint("ChapterStoryView:create = ",chapter_id, "index is ",index)
	require("game.chapter.ChapterStoryView_ui"):create(view,1)
	if view:initView(chapter_id,index) == true then
		return view
	end
end

function ChapterStoryView:initView(chapter_id,index)
	if self:init(true, 0) == false then
    	return false	
	end
	self:setIsHDPanel(true)
	if CCCommonUtilsForLua:isIosAndroidPad() then 
			self:setScale(2)
	end
	-- body
	local utils = cc.FileUtils:getInstance()
	-- body
	CCLoadSprite:call("loadDynamicResourceByName", "Chapter_Story_1")
	CCLoadSprite:call("loadDynamicResourceByName", "Chapter_Story_2") 
	
	self.m_index = tonumber(index)
	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
			--self:onTouchMoved(x, y)
		else
			self:onTouchEnded(x, y)
		end
	end

	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)


	self.ui.m_chapterLabel:setString(_lang(CCCommonUtilsForLua:getPropById(chapter_id,"title")))
	self.ui.m_detailLabel:setString(_lang(CCCommonUtilsForLua:getPropById(chapter_id,"describe")))
	self:initScreenAni()

	local pic_path = CCCommonUtilsForLua:getPropById(chapter_id,"pic")
	
	MyPrint("ChapterStoryViewZ pic_path",pic_path,"and chapter_id ",chapter_id)
	if pic_path == nil or  pic_path == "" then 
		pic_path = "story_guide_01.png"	
	end
	
	local spr = CCLoadSprite:call("createSprite", pic_path)
	if spr then 
		local size  =  spr:getContentSize()
		self.ui.m_middleNode:addChild(spr)
		MyPrint("add spr ",size.width,"pic ",pic_path)
	end
	return true
end

function ChapterStoryView:initScreenAni()
	if self.m_index ~= 1 or ChapterController:getInstance().m_StoryIsOver  == true then 
		MyPrint("StoryIsJump index ,",self.m_index)
		return 
	end
	self:onAniOver() --去掉提线木偶
	-- self.ui.m_chapterLabel:setVisible(false)
	-- self.ui.m_detailLabel:setVisible(false)
	-- self.ui.m_middleNode:setVisible(false)
	-- self:createAndAdd("v1")
end

function  ChapterStoryView:createAndAdd( ani_name )
	local utils = cc.FileUtils:getInstance()
	-- body
	local dpath = cc.FileUtils:getInstance():getWritablePath() .. "dresource/"
	local json ="Spine/chapter/op_stb05_exp_V3.json"
	local atlas = dpath .. "General_Chapter.atlas"
	if utils:isFileExist(json) and utils:isFileExist(atlas) then
		self.animationObj = IFSkeletonAnimation:call("create", json, atlas)
		MyPrint("create ani  is ok ")
	else
		--如果资源加载失败跳转到章节静态页面
		MyPrint("ChapterStoryView ani load error ")
		self:onAniOver() 
		return 
	end
	MyPrint("ChapterStoryView:createAndAdd")
	local size = cc.Director:getInstance():getIFWinSize()
	MyPrint("local size w",size.width,"h " , size.height)
	self.animationObj:setScale(0.7)
	if self.animationObj ~= nil then 
		MyPrint("animationObj added is ok ani_name  ",ani_name)
		self:addChild(self.animationObj)
		self.animationObj:setAnimation(0,ani_name,false)
		self.animationObj:setPosition(ccp(size.width/2,0))
	end

	self.animationObj:registerSpineEventHandler(function(event) self:spineEventHandler(event) end, spEventType.SP_ANIMATION_COMPLETE)
	self.animationObj:setOpacity(0)
	local fadeIn = cc.FadeIn:create(0.6)
	self.animationObj:runAction(fadeIn)

	if CCCommonUtilsForLua:isIosAndroidPad() then
		self:setContentSize(size) 
		self.animationObj:setScale(0.65)
		self.animationObj:setPosition(ccp(size.width/2,size.height/4 ))
		MyPrint("now set HD")
	end
end

function ChapterStoryView:spineEventHandler(event)
	dump(event ,"ChapterStoryView:spineEventHandler")
	if event ~= nil and event.type == "complete" then
		local ani_name = event.animation
		MyPrint("setCompleteListener called，=" ,ani_name)
		if ani_name == "v1" then 
			self.m_aniName = "v2"
			self:fadeOut()
		elseif ani_name == "v2" then
			 self.m_aniName = "v3"
			 self:fadeOut()
		elseif ani_name == "v3" then
			self.m_aniName = "v4" 
			self:fadeOut()
		elseif ani_name == "v4" then
			self.m_aniName = "v5" 
			self:fadeOut()
		elseif ani_name == "v5" then
			self.m_aniName = "none"
			self:fadeOut()
			return
		end
	end
end

function ChapterStoryView:fadeOut( )
	local fadeout = cc.FadeOut:create(1)
	local function callback() 
		self.animationObj:removeFromParentAndCleanup(true)
		self.animationObj = nil
		if self.m_aniName ~= "none" then
			self:addShowChapterContent()
		else
			self:onAniOver()
		end
		MyPrint("ChapterStoryView:fadeOut callback")
    end
    local call = cc.CallFunc:create(callback)
    local sequence = cc.Sequence:create(
        fadeout, 
     	call
     	)
    self.animationObj:runAction(sequence)
end

function ChapterStoryView:onAniOver(  )
	-- body
	ChapterController:getInstance().m_StoryIsOver = true
	self.ui.m_chapterLabel:setVisible(true)
	self.ui.m_detailLabel:setVisible(true)
	self.ui.m_middleNode:setVisible(true)
	if self.animationObj ~= nil then
		self.animationObj:removeFromParentAndCleanup(true)
	end
end

function ChapterStoryView:addShowChapterContent( )
	-- body
	self:initStringShow()
    local delay = cc.DelayTime:create(0)
    local function callback() 
    	self:onCallBack()
    end
    local call = cc.CallFunc:create(callback)
    local sequence = cc.Sequence:create(
        delay, 
     	call
     	)
    self:runAction(sequence)
end

function ChapterStoryView:initStringShow( ... )
	-- body
end

function ChapterStoryView:onCallBack()
	-- body
	MyPrint("ChapterStoryView:onCallBack")

	self:createAndAdd(self.m_aniName)
end

function ChapterStoryView:onCloseClick(pSender, event)
	PopupViewController:call("removePopupView", self)
end

function  ChapterStoryView:initReward( task )
	
end


function ChapterStoryView:onEnter() 
 	
end


function ChapterStoryView:onExit()

end

function  ChapterStoryView:onTouchBegan( x,y )
	-- body
	MyPrint("ChapterStoryView:onTouchBegan")
	return true
end

function ChapterStoryView:onTouchEnded( x,y )
	-- body
	if self.ui.m_chapterLabel:isVisible() == false then 
		self:onAniOver()
		return
	end
	-- self:openDialogView()
	self:openTaskView()
	ChapterController.getInstance():setTaskStatus(true)
	PopupViewController:call("removePopupView", self)
end

function ChapterStoryView:openDialogView( )
	local index = tonumber(self.m_index)
	if self.m_index == 1 then 
		self.m_data  = ChapterController.getInstance():getFirstChapterData()
	else
		self.m_data  = ChapterController.getInstance():getCHapterData(index )	
	end	
	MyPrint("openDialogView and index ",index)
	self.m_nowid = CCCommonUtilsForLua:getPropById(self.m_data.id ,"talk")
	MyPrint("ChapterRewardView:openDialogView ",self.m_nowid)
	local view   = require("game.chapter.ChapterDialogView"):create(self.m_data)
	PopupViewController:call("addPopupView", view,true)
end

function ChapterStoryView:openTaskView(  )
	-- body
	ChapterController:getInstance():openChapterView()
end
return ChapterStoryView
 