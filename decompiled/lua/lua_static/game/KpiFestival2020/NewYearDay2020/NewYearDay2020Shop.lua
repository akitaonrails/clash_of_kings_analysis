-- @Author: tangwen
-- @Desc:   元旦商店
-- @Note:   None

local superClass = require("game.activity.BlackFriday2019.BlackFriday2019Shop")
local NewYearDay2020Shop = class("NewYearDay2020Shop",superClass)

function NewYearDay2020Shop:getShopMgrIns(  )
    return require("game.KpiFestival2020.NewYearDay2020.NewYearDay2020Mgr").getInstance():getShopMgrIns()
end

function NewYearDay2020Shop:setAdImage(  )
    local sf = utils.getSafeSpriteFrame("nyd_2020_01.png","blankFrame.png")
    self.m_adPic1:setSpriteFrame(sf)

    self:makeCdTime()
end

function NewYearDay2020Shop:makeCdTime(  )
	local _,ed = require("game.KpiFestival2020.NewYearDay2020.NewYearDay2020Mgr").getInstance():isActivityOpenWithTime()
	if ed then
		self.m_leftTime2:setLocalZOrder( 2 )
		utils.attachBgToLabel( self.m_leftTime2 )
		utils.attachCDForLabel( self.m_leftTime2, ed,nil,nil,nil,'182078' )
	end
end

return NewYearDay2020Shop

