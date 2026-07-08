--周年倒计时海报界面
local SevenYearCountDownPost = class("SevenYearCountDownPost", function( )
	  return PopupBaseView:create()
end)

function  SevenYearCountDownPost:ctor()
      self.ctrl = require("game.SevenYearCountDown.SevenYearCountDownCtl").getInstance()
	
end

function SevenYearCountDownPost:create()
	local view = SevenYearCountDownPost.new()
	CCLoadSprite:call("loadDynamicResourceByName", "SevenYearCountDown_face")
	Drequire("game.SevenYearCountDown.SevenYearCountDownPost_ui"):create(view, 0)

	if view:initNode() then return view end
end

function SevenYearCountDownPost:initNode( )
	self.ctrl:reqData()
    return true
end

function SevenYearCountDownPost:refreshUI()
	-- self.ui.m_shareBtn:setEnabled(self.ctrl.shareNum > 0)
	local leftTime = self.ctrl.shareEnd - getTimeStamp()
	local day = 24*60*60
	self.ui.m_nodeDay:setVisible(leftTime >= day)
    local sf = CCLoadSprite:call("getSF", "SevenYearCountDown_"..math.ceil(leftTime/day)..".png")
    self.ui.m_sprDay:setSpriteFrame(sf)
	self.ui.m_sprNum:setVisible(leftTime < day)
    if leftTime < day then
		if not self.entry then
			local function update(dt) self:updateTime(dt) end
			self.entry = self:getScheduler():scheduleScriptFunc(update, 1, false)
			self:updateTime(0)
		end
     end
end


function SevenYearCountDownPost:onClickShare( ... )
	-- self.ui.m_shareBtn:setEnabled(false)
    self:share()
end 
function SevenYearCountDownPost:share()
    -- 绘制图片
	local renderNode = cc.Node:create()
	local size = self.ui.m_nodePost:getContentSize()
	--海报
	local postPic = CCLoadSprite:createSprite("SevenYearCountDown_share.png")
	postPic:setPosition(cc.p(477/2, 683/2))
	renderNode:addChild(postPic)

	local texture = cc.RenderTexture:create(477, 683)
	texture:beginWithClear(0, 0, 0, 0.5)
	renderNode:visit()
	texture:endToLua()

	local fileName = "share_" .. getTimeStamp() .. ".png"
   local picPath = CCFileUtils:sharedFileUtils():getWritablePath() .. fileName
   
	local function savePic( )
		texture:saveToFile(fileName,false)
	end
	local function callback(tblData)
		if tblData.shareResult == 1 and self.ctrl.shareNum > 0 then
			self.ctrl:reqShare(function()
				self:refreshUI()
			end)
			
		end
	end

	local function openShareView()
	    local view = Drequire("game.CommonPopup.CommonShareView"):create(3, "", picPath, callback, "SevenYearCountDownPost")
		if view and view:hasAnyShareChannel() then
			PopupViewController:addPopupView(view)	
		else
			callback({shareResult=1})
		end
	end
	local callFunc1 = cc.CallFunc:create(savePic)
	local callFunc2 = cc.CallFunc:create(openShareView)
	local delay = cc.DelayTime:create(0.15)
	local seq = cc.Sequence:create(callFunc1,delay,callFunc2)
	self:runAction(seq)
end

function SevenYearCountDownPost:onClickClose( ... )
	-- body
	PopupViewController:call("removePopupView", self)
end
function  SevenYearCountDownPost:updateTime(dt)
	local leftTime = self.ctrl.shareEnd - getTimeStamp()
    if leftTime > 0 then
        self.ui.m_lbCountDown:setString(format_time(leftTime))
    else
        if self.entry then
            self:getScheduler():unscheduleScriptEntry(self.entry)
            self.entry = nil
        end
        
    end
end

function SevenYearCountDownPost:onEnter( )
	registerScriptObserver(self, self.refreshUI, "SevenYearCountDown_refresh")

end



function SevenYearCountDownPost:onExit( )
	unregisterScriptObserver(self, "SevenYearCountDown_refresh")
	if self.entry then
		self:getScheduler():unscheduleScriptEntry(self.entry)
		self.entry = nil
	end
end




return SevenYearCountDownPost