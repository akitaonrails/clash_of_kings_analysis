--打策划活动界面

local FestivalActHitDesignerNode = class('FestivalActHitDesignerNode', cc.Node)

local default_ccb_ui = 'game.FestivalActivities.FestivalActHitDesignerNode_ui'

function FestivalActHitDesignerNode:ctor(actId, ccb_ui)
    
    CCLoadSprite:call("loadDynamicResourceByName", "HitDesigner_face")
    ccb_ui = ccb_ui or default_ccb_ui
    Drequire(ccb_ui):create(self, 0)
	self.actId = actId
    self.controller = require('game.FestivalActivities.FestivalActHitDesignerCtr').getInstance()
    self.help =  CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "help")
	self:initBase()
	self.controller:reqData(actId)
end

function FestivalActHitDesignerNode:create(actId, ccb_ui)
    local node = FestivalActHitDesignerNode.new(actId, ccb_ui)
    if node:initNode() then
        return node
    end
end

function FestivalActHitDesignerNode:initNode()
    return true
end

function FestivalActHitDesignerNode:initBase()
	self.actObj = ActivityController:call("getInstance"):call("getActObj", tostring(self.actId))
    if self.actObj  then
        self.actObj:loadActivityRes()       
    end
    self.bgPic =  CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "picture")
   
    self.help=  CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "help")
	self:changeBg()
    self.ui.m_btnHelp:setVisible( self.help ~= "")
end


function FestivalActHitDesignerNode:changeBg()
	self.ui.m_bgNode:removeAllChildren()
	local bg = CCLoadSprite:createSprite("activity_ad_beiyong.png")
	bg:setScale(0.85)
	if self.bgPic and self.bgPic ~= "" then
		frame = CCLoadSprite:call("getSF", self.bgPic .. ".png")
		if frame then
			bg:setScale(1)
			bg:setSpriteFrame(frame)
		end
	end
	self.ui.m_bgNode:addChild(bg)
end

function FestivalActHitDesignerNode:refreshUI()
 
    ---创建进度
    local progressBarSize = self.ui.m_progressNode:getContentSize()
    local viewWidth = progressBarSize.width - 60
   
    local view =
        createACommonProgressView(
        self.controller.awards,
        self.controller.pro,
        function(one)
            self.controller:reqReward(self.actId, one.index)
        end,
        viewWidth
    )
    if view then
        if self.progressView then
            self.ui.m_progressNode:removeChild(self.progressView)
        end
        view:setPosition(ccp(progressBarSize.width * 0.5, progressBarSize.height * 0.35))
        self.ui.m_progressNode:addChild(view)
        self.progressView = view
        view:scrollToFirstCanRewardNode()
    end

    --刷新按钮
    self.ui.m_btnGo:setEnabled(self.controller.point > 0  and self.controller.todayLeftCount > 0)
    
end


function FestivalActHitDesignerNode:onEnter()
    registerScriptObserver(self, self.refreshUI, "FestivalActHitDesignerCtr_refresh")    
end
function FestivalActHitDesignerNode:onExit()
    unregisterScriptObserver(self, "FestivalActHitDesignerCtr_refresh")
end
function FestivalActHitDesignerNode:onClickGoto()
       if self.controller.point > 0 then
            self.ui.m_btnGo:setEnabled(false)
            CCCommonUtilsForLua.jumpToTarget(11, self.controller.point)
        end
	
end


function FestivalActHitDesignerNode:onClickBtnInfo()   
   
    local view = Drequire('game.FestivalActivities.FestivalActivitiesExplainView'):create(getLang(self.help))
   PopupViewController:addPopupView(view)
  
end
return FestivalActHitDesignerNode
