---王者归来 新玩法介绍ctr
local KingReturnWaysIntroductionCtr = class("KingReturnWaysIntroductionCtr")


local   KingReturnWaysIntroductionInstance =  KingReturnWaysIntroductionInstance or nil
function KingReturnWaysIntroductionCtr.getInstance()
	if  KingReturnWaysIntroductionInstance == nil then
        KingReturnWaysIntroductionInstance = KingReturnWaysIntroductionCtr.new()
	end
	return KingReturnWaysIntroductionInstance
end
function KingReturnWaysIntroductionCtr.purge()
    KingReturnWaysIntroductionInstance = nil
end

function KingReturnWaysIntroductionCtr:ctor()
       
        self.tipsNum = 0
        self.data = {}
end


---请求主界面 协议
function KingReturnWaysIntroductionCtr:reqData()  
    utils.requestServer( 'luckyReturnNewServerReward.getBackRewardInfo', 
        {{"activityId",CCString:create(activityId)}}, nil, function ( tbl )
        local pics = {"newServer_ad1.png","newServer_ad2.png","newServer_ad3.png"}
		 self.data = {}
		 for i, v in ipairs(tbl.backRewardList) do
			local data = {id = v.backId,rewardId = v.reward,isReward = v.status == "1",index = i ,pic = pics[i],reqRewardData = function ()
				-- body
				self:reqFreeReward(v.backId,i)
			end}
			table.insert( self.data,data)
		 end

        CCSafeNotificationCenter:postNotification("KingReturnWaysIntroductionView_refresh")
    end )
   
end
function KingReturnWaysIntroductionCtr:reqFreeReward(id,index)
    utils.requestServer( 'luckyReturnNewServerReward.fetchBackReward', 
        {{"backId",CCString:create(id)}}, nil, function ( tbl )
       
        if tbl.reward then
           createTableFlyReward(tbl.reward)
        end
        if  self.data[index]  then
            self.data[index].isReward = true
        end
        CCSafeNotificationCenter:postNotification("KingReturnWaysIntroductionView_refresh")
    end )
end



function KingReturnWaysIntroductionCtr:getTipsCount ()
    return self.tipsNum
end

function KingReturnWaysIntroductionCtr:getObjIcon()
    local spr = getSafeSprite("newServerIcon_2.png", "Ativity_iconLogo_1.png")
    CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 116, true)
    return spr
end

function KingReturnWaysIntroductionCtr:getObjName ()
    return getLang("45005693") 
end

function KingReturnWaysIntroductionCtr:createView (viewSize)
 
    local view = Drequire("game.activity.toNewServer.KingReturnWaysIntroductionView"):create(viewSize, self)
    return view
end




return KingReturnWaysIntroductionCtr
