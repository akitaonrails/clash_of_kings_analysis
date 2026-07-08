--新服助力 ctr
local RebateNewServerCtr = class("RebateNewServerCtr")


local   RebateNewServerInstance =  RebateNewServerInstance or nil
function RebateNewServerCtr.getInstance()
	if  RebateNewServerInstance == nil then
		 RebateNewServerInstance = RebateNewServerCtr.new()
	end
	return RebateNewServerInstance
end
function RebateNewServerCtr.purge()
    RebateNewServerInstance = nil
end

function RebateNewServerCtr:ctor()

end
-------------------新服界面数据--------------------------

function RebateNewServerCtr:reqNewServerData( ... )
	utils.requestServer( 'luckyReturnNewServerReward.getRewardInfo', 
	{}, nil, function ( tbl )
		self.isBind = tbl.binding == "1"
		self.confirmRewardId = tbl.bindingRewardId

		self.libaoId = tbl.dailyGiftId and tbl.dailyGiftId ~= "" and string.split(tbl.dailyGiftId,";") or {}
		self.dayData = {}
	     local data = {rewardId = tbl.dailyRewardId,isReward = tbl.dailyReward == "1",desc = getLang("45005696"),reqGetReward = function ()
			 -- body
			 self:reqDayReward()
		 end}
		 table.insert(self.dayData,data)
		 CCSafeNotificationCenter:postNotification("RebateNewServer_refresh")
	  
    end )
end
----请求每日领奖信息
function RebateNewServerCtr:reqDayReward( ... )
	utils.requestServer( 'luckyReturnNewServerReward.fetchDailyReward', 
	{}, nil, function ( tbl )
		if tbl.reward then
			createTableFlyReward(tbl.reward)
		 end
		 self.dayData.isReward = true
	    CCSafeNotificationCenter:postNotification("RebateNewServer_refresh")
    end )
end



---请求认证
function RebateNewServerCtr:reqConfirm( key )
	utils.requestServer( 'luckyReturnNewServerReward.binding', 
	{{"key",CCString:create(key)}}, nil, function ( tbl )
    self:parseConfirm(tbl)
	
end )

end
function RebateNewServerCtr:parseConfirm(tbl)
	if tbl.reward then
		createTableFlyReward(tbl.reward)
	 end
	 self.isBind = true
	 CCSafeNotificationCenter:postNotification("RebateAreaConfirmView_refresh")
end
function RebateNewServerCtr:refreshOpenData()
	self.isOpen = isOpen == "1"--0,不在活动时间内;  1,在活动时间内
end


return RebateNewServerCtr
