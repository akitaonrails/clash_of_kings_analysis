--打策划活动 控制类
local FestivalActHitDesignerCtr = class("FestivalActHitDesignerCtr")

local   FestivalActHitDesignerInstance = nil

local FestivalActHitDesignerInstance = FestivalActHitDesignerInstance or nil
function FestivalActHitDesignerCtr.getInstance()
	if FestivalActHitDesignerInstance == nil then
		FestivalActHitDesignerInstance = FestivalActHitDesignerCtr.new()
	end
	return FestivalActHitDesignerInstance
end

function FestivalActHitDesignerCtr:ctor()
	
    self.activityId = "57611"
    
end
function FestivalActHitDesignerCtr:reqData(activityId)
    utils.requestServer( 'festivalview.data', 
            {{"activityId",CCString:create(activityId)}}, nil, function ( tbl )
              
               self:parseData(tbl)
               
            end ,nil)

end
function FestivalActHitDesignerCtr:reqReward(activityId,index)
    utils.requestServer( 'festivalview.reward', 
            {{"activityId",CCString:create(activityId)},{"id",CCInteger:create(index)}}, nil, function ( tbl )
                local awards = tbl.rewardArray
                if awards and #awards > 0 then
                    createTableFlyReward(awards)
                end 
              
                if  self and self.awards[index] then
                    self.awards[index].gained = true
                end
                CCSafeNotificationCenter:postNotification("FestivalActHitDesignerCtr_refresh")
            end ,nil)

end


function FestivalActHitDesignerCtr:parseData(tbl, params)
  --dump(tbl,"FestivalActHitDesignerCtr-------")
	local activityId = tbl.infoDic.activityId
     if activityId ~=  self.activityId then
        return
     end
     --今日剩余次数
    self.todayLeftCount = math.max(tonumber(tbl.maxNum) - tonumber(tbl.num),0)
    --点
    self.point = tonumber(tbl.point_id) or 0
   --当前进度
    self.pro = tonumber(tbl.allScore) / tonumber(tbl.totalScore)
   if tbl.allRewInfo then
    --进度数据
      self.awards = {}
   	  for i, v in ipairs(tbl.allRewInfo) do
        local data = {reward = v.rewardId,index = tonumber(v.id),target = tonumber(v.score),gained = v.hasGet == "2",displayDesc = (v.score*100).."%" }
 
         table.insert( self.awards,data)
      end
   	 
   	  table.sort( self.awards,function ( a,b )
   	  	 return a.index < b.index
   	  end)

    end
    CCSafeNotificationCenter:postNotification("FestivalActHitDesignerCtr_refresh")
end
function FestivalActHitDesignerCtr:popMapHitDesignerPopView(cityIndex)
    if isCrossServerNow() then
		-- 跨服状态，无法查看
	   CCCommonUtilsForLua:call("flyHint", "", "", getLang("137705"))
	   return
	end
	--活动未开启
	local isActOpen = require("game.FestivalActivities.FestivalActivitiesController").getInstance():isActivityOpenById(self.activityId)
	if not isActOpen then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("169042"))
		return
	end

	local data = {
        title =  getLang("52045093"),
        desc2 = getLang("52045094"),
        title1 =  getLang("52045101"),
        btnText = getLang("52045095"),
        desc1Dialog = "",
        tipDialog = "52045096",
        cityIndex = cityIndex,
        matchType =  58	,
        msg = "FestivalActHitDesignerCtr_refresh",
        controller = self:getInstance(),
        rewardId = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "para1")
    }
   
	local para2 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.activityId, "para2")
    --local para2 = "monster_womenDay_face_bust.png|-40,-10|0.8"
	local picStr = string.split(para2,"|")
	if #picStr > 2 then
			data.pic = picStr[1]
			data.picPos = picStr[2]
			data.picScale = picStr[3]
	end
    self:reqData(self.activityId)

	CCLoadSprite:call("loadDynamicResourceByName", "HitDesigner_face")
	local view  = Drequire("game.FestivalActivities.FiveAnniversary.FestivalActGiftWarBoxPopView"):create(data) 
	PopupViewController:addPopupView(view)

end
function FestivalActHitDesignerCtr:getNPCUndersData()
    local para3 = CCCommonUtilsForLua:call('getPropByIdGroup', 'activity_panel', self.activityId, 'para3')
    --local para3= "sk_monster_womenDay_face.atlas|monster_womenDay_face.json|0,0|dj|1"
    local animationStr = string.split(para3, '|')

    if #animationStr >= 5 then
        local dpath = CCFileUtils:sharedFileUtils():getWritablePath() .. 'dresource/'
        local json = dpath .. animationStr[2]
        local atlas = dpath .. animationStr[1]

        local posStr = string.split(animationStr[3], ',')
        local pos = cc.p(0, 0)
        if #posStr > 1 then
            pos = cc.p(posStr[1], posStr[2])
        end
        ----npc数据
        local data = {
        json = animationStr[2],
        atlas = animationStr[1], 
        aniNames = string.split(animationStr[4], ','),
        pos = pos ,
        scale = tonumber(animationStr[5]),
        scroreName = "cpnAllScore",
        }
        local para4 = CCCommonUtilsForLua:call('getPropByIdGroup', 'activity_panel', self.activityId, 'para4')
        data.allStage = para4 == "" and {} or string.split(para4, ';')
       
        return data
    end
    return nil
end
return FestivalActHitDesignerCtr