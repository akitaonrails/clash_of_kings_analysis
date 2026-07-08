local LuaAdCommandCtl = class("LuaAdCommandCtl")

--看广告奖道具
local getShowAdGoodsCMd = class("getShowAdGoodsCMd",LuaCommandBase)
function getShowAdGoodsCMd.req(type)
    local ret = getShowAdGoodsCMd.new()    
    ret:initWithName("ad.reward")
    ret:putParam("type",CCInteger:create(type))
    ret:send()
end
function getShowAdGoodsCMd:handleReceive(dict)
    local tbl,params = self:parseMsg(dict)
    if type(tbl)=='boolean' then
        return tbl
    end
    require("game.controller.LuaAdController").getInstance():setData(tbl)
    LuaAdCommandCtl:responseGetGoods(tbl)
    return true
end


----------------------------------LuaAdCommandCtl----------------------------------
--解析奖励信息
function LuaAdCommandCtl:parseReward(info)
    if info.reward then		
		local allRewards = {}
		for k, v in pairs(info.reward) do
			allRewards[#allRewards + 1] = v
        end
        if not self.isShowRwd then
            createTableFlyReward(allRewards)
        else
            local function callBack()
                createTableFlyReward(allRewards)
            end
            local view = Drequire("game.CommonPopup.RewardShowAndGetNewView").create(allRewards, getLang("9200137"))
            if view then
                view:setCalllBack(callBack)
                PopupViewController:addPopupView(view)
            else
                callBack()
            end
        end
	end
end

--文明结晶
function LuaAdCommandCtl:reqADGoods(type, isShowRwd)
    self.isShowRwd = isShowRwd
    getShowAdGoodsCMd.req(type)
end

function LuaAdCommandCtl:responseGetGoods(info)
    self:parseReward(info)
    CCSafeNotificationCenter:postNotification("msg.getAdReward.refresh")
end

return LuaAdCommandCtl