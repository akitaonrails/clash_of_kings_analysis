---王者归来去新服后icon
local ReturnToNewServerIcon = class("ReturnToNewServerIcon",
	function()
		return cc.Node:create()
	end
)

function ReturnToNewServerIcon.create(iconSize, contentSize)
	local view = ReturnToNewServerIcon.new()
	if view:initView(iconSize, contentSize) then
		return view
	end
end

function ReturnToNewServerIcon:initView(iconSize, contentSize)
	self:setContentSize(iconSize)
    self.ctl = require("game.activity.toNewServer.RebateArea.RebateAreaMainViewCtr").getInstance()
	--icon
	local icon = CCLoadSprite:createSprite("icon_newServer.png")
	icon:setPosition(cc.p(iconSize.width * 0.5, iconSize.height * 0.5))
	self:addChild(icon)
    
	local labelBg = CCLoadSprite:call("createSprite", "shengdianBoard_03.png")
	labelBg:setPosition(cc.p(iconSize.width * 0.5, 10))
	self:addChild(labelBg)

	self.label = cc.Label:createWithSystemFont(getLang("45005683"), "Helvetica", 16, cc.size(0.0, 0))
	self.label:setColor(cc.c3b(255, 250, 230))
	self.label:setPosition(labelBg:getPosition())
	self:addChild(self.label)
	self:updateUI()

	return true
end

function ReturnToNewServerIcon:updateUI()
   if self.sceneId and self.sceneId ~= SCENE_ID_MAIN then
		self:setVisible(false)
		return
	end
    if not self.ctl:isNewServerOpen() then
    	self:setVisible(false)
    	return
    end
	self:setVisible(true)
	if not self.entry1 then
		self.entry1 = tonumber(self:getScheduler():scheduleScriptFunc(function(dt)
			self:onUpdateTime(dt)
				end, 1, false))
	end
	
end

function ReturnToNewServerIcon:touchEvent()
    local view = Drequire("game.activity.toNewServer.RebateArea.RebateAreaMainView"):create()
	PopupViewController:addPopupInView(view)
end

function ReturnToNewServerIcon:onSceneChanged(sceneId)
	self.sceneId = sceneId
	self:updateUI()
end
function ReturnToNewServerIcon:onUpdateTime(dt)
   
    	self:setVisible(self.ctl:isNewServerOpen())
end

function ReturnToNewServerIcon:onEnter()
	
end
function ReturnToNewServerIcon:onExit()
	if self.entry1 then
        self:getScheduler():unscheduleScriptEntry(self.entry1)
        self.entry1 = nil
    end 
end

return ReturnToNewServerIcon
