-- @Author:fenghaibin 
-- @Date: 2021-07-16
-- @Description: 老三样活动拆分 纳福页面

local superClass = Drequire("game.activity.BlackFriday2019.BlackFriday2019Nafu")
local NewKpiFestivalThreeNafu = class("NewKpiFestivalThreeNafu", superClass)

function NewKpiFestivalThreeNafu:create(data,mgrIns)
    local view = NewKpiFestivalThreeNafu.new()
    local basinMgrIns = require("game.KpiFestival2020.NewKpiFestivalThree.NewKpiFestivalThreeMgr").getInstance():getBasinMgrIns()
    Drequire("game.activity.GoldBasin.GoldBasinNafu_ui"):create(view, 0)
    if view:initView(data,basinMgrIns) then
    	view:handleBg()
    	return view 
    end
end

function NewKpiFestivalThreeNafu:setBasinBg(  )
	local sf = utils.getSafeSpriteFrame("NewKpiFestivalThree_03.png","blankFrame.png")
	self.ui.m_topBg:setSpriteFrame(sf)
    self.ui.m_topBg:setPositionY(self.ui.m_topBg:getPositionY()-25)

	self:makeCdTime()
end

function NewKpiFestivalThreeNafu:makeCdTime(  )
	local _,ed = require("game.KpiFestival2020.NewKpiFestivalThree.NewKpiFestivalThreeMgr").getInstance():isActivityOpenWithTime()
	if ed then
		self.ui.m_leftTime2:setPositionY( self.ui.m_topBg:getPositionY(  ) - self.ui.m_topBg:getContentSize(  ).height / 2 - 80)
		utils.attachBgToLabel( self.ui.m_leftTime2 )
		utils.attachCDForLabel( self.ui.m_leftTime2, ed,nil,nil,nil,'182078' )
	end
end

return NewKpiFestivalThreeNafu