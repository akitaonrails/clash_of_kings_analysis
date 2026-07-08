-- @Author:fenghaibin 
-- @Date: 2021-07-16
-- @Description: 老三样活动拆分 商店页面

local superClass = Drequire("game.activity.BlackFriday2019.BlackFriday2019Shop")
local NewKpiFestivalThreeShop = class("NewKpiFestivalThreeShop",superClass)

function NewKpiFestivalThreeShop:getShopMgrIns(  )
    return require("game.KpiFestival2020.NewKpiFestivalThree.NewKpiFestivalThreeMgr").getInstance():getShopMgrIns()
end

function NewKpiFestivalThreeShop:setAdImage(  )
    local sf = utils.getSafeSpriteFrame("NewKpiFestivalThree_01.png","blankFrame.png")
    self.m_adPic1:setSpriteFrame(sf)

    self:makeCdTime()
end

function NewKpiFestivalThreeShop:makeCdTime(  )
	local _,ed = require("game.KpiFestival2020.NewKpiFestivalThree.NewKpiFestivalThreeMgr").getInstance():isActivityOpenWithTime()
	if ed then
		self.m_leftTime2:setLocalZOrder( 2 )
		utils.attachBgToLabel( self.m_leftTime2 )
		utils.attachCDForLabel( self.m_leftTime2, ed,nil,nil,nil,'182078' )
	end
end

return NewKpiFestivalThreeShop

