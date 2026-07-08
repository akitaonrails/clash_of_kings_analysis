-- @Author:fenghaibin 
-- @Date: 2020-01-06
-- @Description: 每日必买背景页 -- 适配pad 上下滑动

local MustBuyDailyView = class("MustBuyDailyView", function() return cc.Layer:create() end)
MustBuyDailyView.__index =  MustBuyDailyView

function MustBuyDailyView:create(viewSize)
    local view = MustBuyDailyView.new()
    
    viewSize = GlobalDataCtr.setViewCokPaymentLayerSize(viewSize,66)
    Drequire("game.WelfareIntegrate.mustBuyDaily.MustBuyDailyView_ui"):create(view, 0, viewSize)
    if view:initView() then
        return view
    end
    return false
end

function MustBuyDailyView:initView()
    local _data = {{}}
    self.ui:setTableViewDataSource("m_tableView", _data)

    local winsize = cc.Director:getInstance():getIFWinSize()
    local rate = winsize.width/winsize.height
    if rate > 0.6 then
        self.ui.m_tableView:setTouchEnabled(true)
    else
		self.ui.m_tableView:setTouchEnabled(false)
    end

    --打开界面打点
	local uid = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("uid")
	local now = getWorldTime()
    

    return true
end


return MustBuyDailyView