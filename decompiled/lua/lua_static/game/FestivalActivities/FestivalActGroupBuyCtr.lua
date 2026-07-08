----------------
---皮肤团购ctr
----------------
local FestivalActGroupBuyCtr = class("FestivalActGroupBuyCtr")


local   FestivalActGroupBuyCtrInstance = nil

local FestivalActGroupBuyCtrInstance = FestivalActGroupBuyCtrInstance or nil
function FestivalActGroupBuyCtr.getInstance()
	if FestivalActGroupBuyCtrInstance == nil then
		FestivalActGroupBuyCtrInstance = FestivalActGroupBuyCtr.new()
	end
	return FestivalActGroupBuyCtrInstance
end

function FestivalActGroupBuyCtr:ctor()
     self.actData = {}
     
end

---主界面
function FestivalActGroupBuyCtr:reqData(activityId)
    utils.requestServer( 'skinGroupBuy.info', 
    {}, nil, function ( tbl )
      self.activityId = activityId
      self:parseData(tbl)
    end )
end

function FestivalActGroupBuyCtr:parseData(tbl)
    --dump(tbl,"FestivalActGroupBuyCtr----")
    local activityId = self.activityId
    if not  self.actData[activityId] then
        self.actData[activityId]  = {}
    end
    local actData =  self.actData[activityId]
    --阶段
    if tbl.stage then
        --0预定阶段 1尾款阶段 
        actData.stage =  tonumber(tbl.stage)
     end
     --是否支付定金
    if tbl.isPayDeposit then
        actData.isPayReserved = tbl.isPayDeposit == "1"
    end
     --是否支付尾款
    if tbl.isPay then
        actData.isPay = tbl.isPay == "1"
    end
    
    --预订人数
    if tbl.number then
        actData.peopleNum = tonumber(tbl.number )
    end
    --原价
    if tbl.price then
        actData.price = tonumber(tbl.price )
    end
    --尾款
    if tbl.nowPrice then
        actData.discountPrice = tonumber(tbl.nowPrice )
    end
    --定金
    if tbl.deposit then
        actData.reservePrice = tonumber(tbl.deposit )
    end
   local dict = CCDictionary:create()
   dict:setObject(CCString:create(activityId), "activityId")
   CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_DATA", dict)
end

---预约
function FestivalActGroupBuyCtr:reqReserve(activityId)
    utils.requestServer( 'skinGroupBuy.reserve', 
            {}, nil, function ( tbl )
               self:reqData(activityId)
             end )
end
--付尾款
function FestivalActGroupBuyCtr:reqPay(activityId)
    utils.requestServer( 'skinGroupBuy.buy', 
            {}, nil, function ( tbl )
               
                if tbl.reward and #tbl.reward > 0 then
                    createTableFlyReward(tbl.reward )
                end 
                self:reqData(activityId)
            end )
end



function FestivalActGroupBuyCtr:getData(actId)
    if self.actData[actId] then
        return self.actData[actId]
    end
    return nil
end


function FestivalActGroupBuyCtr:getRedDotNum( actId )
    local redNum = 0
    return redNum
end

return FestivalActGroupBuyCtr