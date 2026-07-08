--周年倒计时领奖界面
local SevenYearCountDownReward = class("SevenYearCountDownReward", function( )
	  return PopupBaseView:create()
end)

function  SevenYearCountDownReward:ctor(index)
    self.ctrl = require("game.SevenYearCountDown.SevenYearCountDownCtl").getInstance()
    self.index = index
	
end

function SevenYearCountDownReward:create(index)
	local view = SevenYearCountDownReward.new(index)
	
	Drequire("game.SevenYearCountDown.SevenYearCountDownReward_ui"):create(view, 0)

	if view:initNode() then return view end
end

function SevenYearCountDownReward:initNode( )
    
    local data = self.ctrl.reward[ self.index]
    if data then
        self.ui.m_btnReward:setEnabled(data.isUnLock and (not data.isReward))
        local actId = data.activityId
        local xml = self.ctrl.actDataXml[actId] or {}
        
        self.ui.m_lbDesc:setString(getLang(xml.desc or ""))
        self.ui.m_lbTitle:setString(getLang(xml.name or ""))
        local size = self.ui.m_bgNode:getContentSize()
        local picName = xml.adPic and  xml.adPic.."1.png" or ""
        local bg = CCLoadSprite:createSprite(picName)
        self.ui.m_bgNode:addChild(bg)
        bg:setPosition(ccp(size.width/2,size.height/2))
        if data.isUnLock and not data.isReward then
           self.par = self:createPar()
           self.ui.m_nodePar:addChild(self.par)
        end
    end
  
	return true
end

function SevenYearCountDownReward:createPar()
	local node = cc.Node:create()
	local beginColor = cc.c4b(0, 0, 0, 0)
	local endColor = cc.c4b(0, 0, 0, 0)
	for i = 1, 3 do
		local path = string.format("Loading_%d", i)
		local particle = ParticleController:call("createParticle", path)
		if (i == 1) then
			beginColor = cc.c4b(255 / 255, 200 / 255, 100 / 255, 100 / 255)
		elseif (i == 2) then
			beginColor = cc.c4b(255 / 255, 200 / 255, 0 / 255, 100 / 255)
		else
			beginColor = cc.c4b(255 / 255, 255 / 255, 255 / 255, 100 / 255)
		end

		particle:setStartColor(beginColor)
		particle:setEndColor(endColor)
		particle:setContentSize(cc.size(1000, 1000))
		node:addChild(particle)
	end
	return node
end

function SevenYearCountDownReward:onBtnClickReward( ... )
    self.ui.m_btnReward:setEnabled(false)
    local data = self.ctrl.reward[ self.index]
    self.ctrl:reqReward(data.index,function()
        self.ui.m_btnReward:setEnabled(false)
        if self.par then
            self.par:removeFromParent()
        end
    end)

end 
function SevenYearCountDownReward:onCloseButtonClick( ... )
	-- body
	PopupViewController:call("removePopupView", self)
end

function SevenYearCountDownReward:onEnter( )
 
end



function SevenYearCountDownReward:onExit( )
   
end




return SevenYearCountDownReward