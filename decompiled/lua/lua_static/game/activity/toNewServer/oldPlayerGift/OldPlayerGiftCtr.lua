local OldPlayerGiftCtr = class("OldPlayerGiftCtr")

-----------------------消息协议-----------------------------

---领奖协议
local  OldPlayerGiftCmd = class("OldPlayerGiftCmd", LuaCommandBase)
function OldPlayerGiftCmd.create()
    local ret = OldPlayerGiftCmd.new()
    ret:initWithName("luckyreturn.offlinedata")   
    ret:send()
end

function OldPlayerGiftCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("FOldPlayerGiftCmd:handle error+++")
        return tbl
    end
    dump(tbl, "OldPlayerGiftCmd:handleReceive+++ ")
   
    OldPlayerGiftCtr.getInstance():parseUIData(tbl)
    return true
end


local  OldPlayerGiftRewardCmd = class("OldPlayerGiftRewardCmd", LuaCommandBase)
function OldPlayerGiftRewardCmd.create()
    local ret = OldPlayerGiftRewardCmd.new()
    ret:initWithName("luckyreturn.offlinereward")   
    ret:send()
end

function OldPlayerGiftRewardCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then
        Dprint("FOldPlayerGiftCmd:handle error+++")
        return tbl
    end
    dump(tbl, "OldPlayerGiftRewardCmd:handleReceive+++ ")

    if tbl.rewardArray then
        local allRewards = {}
        for k, v in pairs(tbl.rewardArray) do
            allRewards[#allRewards + 1] = v
        end
        createTableFlyReward(allRewards)
    end
    OldPlayerGiftCtr.getInstance():parseUIData(tbl)

    return true
end



-----------------------消息协议-end----------------------------



local   OldPlayerGiftInstance =  OldPlayerGiftInstance or nil
function OldPlayerGiftCtr.getInstance()
	if  OldPlayerGiftInstance == nil then
		 OldPlayerGiftInstance = OldPlayerGiftCtr.new()
	end
	return OldPlayerGiftInstance
end
function OldPlayerGiftCtr.purge()
    OldPlayerGiftInstance = nil
end

function OldPlayerGiftCtr:ctor()
        self.rewardArr = {} 
        self.tipsNum = 0
        local moneyStr = CCCommonUtilsForLua:call("getPropByIdGroup","data_config", "king_return","k3") or ""
        self.money =  LuaController:call("getDollarString", moneyStr, "")
end


---请求主界面 协议
function OldPlayerGiftCtr:reqData()  
    OldPlayerGiftCmd.create()
   
end
--请求领奖协议
function OldPlayerGiftCtr:reqRewardData()  
    OldPlayerGiftRewardCmd.create()
   
end

function OldPlayerGiftCtr:parseUIData( tbl)
    dump(tbl,"OldPlayerGiftCtr:parseData-----",10)
    if tbl.alreadyReward then
        self.isGetReward = tonumber(tbl.alreadyReward)
    end
    if tbl.rewardId then
        self.rewardId = tbl.rewardId 
        local rewardList = {}
         local rwdData = arrayToLuaTable(GlobalData:call("getCachedRewardData",tbl.rewardId))
         dump(rwdData,"rwdData---")
         if #rwdData == 0 then
             table.insert(rewardList,tbl.rewardId)
         else
             self:refreshRewardData()
         end
         if #rewardList > 0 then
            GlobalData:call("shared"):call("requestMultiRewardData", rewardList)
         end
     
    end

    if  tbl.rewardArray then
        --领奖
        self.isGetReward = true
    end
   
    CCSafeNotificationCenter:postNotification("OldPlayerGiftView_refresh") 

    
end

function OldPlayerGiftCtr:refreshRewardData()    
        self.rewardArr = arrayToLuaTable(GlobalData:call("getCachedRewardData",self.rewardId))
end     


function OldPlayerGiftCtr:getTipsCount ()
    return self.tipsNum
end

function OldPlayerGiftCtr:getObjIcon()
    local spr = getSafeSprite("wangzhe_icon.png", "Ativity_iconLogo_1.png")
    CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 116, true)
    return spr
end

function OldPlayerGiftCtr:getObjName ()
    return getLang("650329") -- 650329 = 回归豪礼
end

function OldPlayerGiftCtr:createView (viewSize)
    -- local view = Drequire("game.activity.toNewServer.KingReturnDiscountView"):create(viewSize, self)
    -- return view
    local view = Drequire("game.activity.toNewServer.oldPlayerGift.OldPlayerGiftView"):create(viewSize, self)
    return view
end




return OldPlayerGiftCtr
