-- @Author: tangwen
-- @Desc:   元旦纳福界面
-- @Note:   None
local superClass = Drequire("game.activity.BlackFriday2019.BlackFriday2019Nafu")
local NewYearDay2020Nafu = class("NewYearDay2020Nafu", superClass)

function NewYearDay2020Nafu:create(data,mgrIns)
    local view = NewYearDay2020Nafu.new() 
    local basinMgrIns = require("game.KpiFestival2020.NewYearDay2020.NewYearDay2020Mgr").getInstance():getBasinMgrIns()
    Drequire("game.activity.GoldBasin.GoldBasinNafu_ui"):create(view, 5)
  

    if view:initView(data,basinMgrIns) then
	
    	view:handleBg()
    	return view 
    end
end

function NewYearDay2020Nafu:setBasinBg(  )
	local sf = utils.getSafeSpriteFrame("nyd_2020_03.png","blankFrame.png")
	self.ui.m_topBg:setSpriteFrame(sf)
	self.ui.m_topBg:setPositionY(self.ui.m_topBg:getPositionY()-25)

	self:makeCdTime()
end

function NewYearDay2020Nafu:makeCdTime(  )
	local _,ed = require("game.KpiFestival2020.NewYearDay2020.NewYearDay2020Mgr").getInstance():isActivityOpenWithTime()
	if ed then
		self.ui.m_leftTime2:setPositionY( self.ui.m_topBg:getPositionY(  ) - self.ui.m_topBg:getContentSize(  ).height / 2 - 80)
		utils.attachBgToLabel( self.ui.m_leftTime2 )
		utils.attachCDForLabel( self.ui.m_leftTime2, ed,nil,nil,nil,'182078' )
	end
end

return NewYearDay2020Nafu