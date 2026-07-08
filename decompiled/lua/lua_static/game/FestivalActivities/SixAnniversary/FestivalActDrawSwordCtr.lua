----------------
--拔出石中剑 控制类
----------------
local FestivalActDrawSwordCtr = class("FestivalActDrawSwordCtr")


local   FestivalActDrawSwordCtrInstance = nil

local FestivalActDrawSwordCtrInstance = FestivalActDrawSwordCtrInstance or nil
function FestivalActDrawSwordCtr.getInstance()
	if FestivalActDrawSwordCtrInstance == nil then
		FestivalActDrawSwordCtrInstance = FestivalActDrawSwordCtr.new()
	end
	return FestivalActDrawSwordCtrInstance
end

function FestivalActDrawSwordCtr:ctor()
     self.actData = {}
     self.rankData = {}
end
--主界面请求
function FestivalActDrawSwordCtr:reqData(activityId)
    utils.requestServer( 'festivalview.data', 
    {{"activityId",CCString:create(activityId)}}, nil, function ( tbl )
    
      self:parseData(tbl)
    end )
end

function FestivalActDrawSwordCtr:parseData(tbl)
	--dump(tbl,"FestivalActDrawSwordCtr:parseData-----")
	local activityId = tbl.infoDic.activityId
	if not activityId or activityId == "" then
		return
    end	 
    if tbl.refresh then
        tbl = tbl.refresh
    end 
    if not  self.actData[activityId] then
        self.actData[activityId]  = {}
    end
  
    if tbl.attrs then
        self.actData[activityId].pointData = {}
        local para3 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", activityId, "para3")
        --para3 = "671085;671086;671087;671088;671089"
        local names = string.split(para3,";")
        for i,v in ipairs(tbl.attrs) do
            local data = {}
            data.limit = tonumber(v.maxNum)
            data.point = tonumber(v.nowNum)
            data.name = names[i]
            data.lightUpNum = tonumber(v.lightUpNum)
            table.insert(self.actData[activityId].pointData,data)
        end
       
    end
    if tbl.itemId then
        self.actData[activityId].itemId = tbl.itemId
        self.actData[activityId].itemNum = getToolCount(tbl.itemId)
    end
    
    if tbl.isRewarded then
        self.actData[activityId].isDone = tbl.isRewarded == "1"
    end

   local dict = CCDictionary:create()
   dict:setObject(CCString:create(activityId), "activityId")
   CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_DATA", dict)
   CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_RED_DOT",dict)
  
end

--拔剑请求
function FestivalActDrawSwordCtr:reqDrawSword(activityId)

    utils.requestServer( 'festivalview.random', 
            {{"activityId",CCString:create(activityId)}}, nil, function ( tbl )
            --dump(tbl,"reqDrawSword---")
            self:parseDrawSword(tbl)
           
        end )

end
function FestivalActDrawSwordCtr:parseDrawSword(tbl)
    -- body
    local activityId = tbl.infoDic.activityId
	if not activityId or activityId == "" then
		return
    end	 
    if tbl.normalReward and #tbl.normalReward > 0 then
        createTableFlyReward(tbl.normalReward)
     end
    if tbl.finalReward and #tbl.finalReward > 0 then
         self.actData[tbl.infoDic.activityId].isDone =  true
         createTableFlyReward(tbl.finalReward)
    end
    if tbl.isSuccess then
        local para4 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", activityId, "para4")
        --para4 = "45005612;9201411;9201412;45005601"
        local tipDialog = string.split(para4,";")
        local tip = ""
        if tbl.isSucces == "1" then
          -- 拔剑成功
           tip = tipDialog[1] or ""
        else
          --拔剑失败
           local random = math.random(2,#tipDialog)
           tip = tipDialog[random] or ""
           self.actData[tbl.infoDic.activityId].playFailed = true
        end
        CCCommonUtilsForLua:call("flyHint", "", "", getLang(tip))
    end
    
    local dict = CCDictionary:create()
    dict:setObject(CCString:create(activityId), "activityId")
    CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_DATA", dict)
    CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_RED_DOT",dict)
end

--加点请求
function FestivalActDrawSwordCtr:reqAddPoint(activityId,index)

    utils.requestServer( 'festivalview.donate', 
            {{"activityId",CCString:create(activityId)},{"type",CCInteger:create(index)}}, nil, function ( tbl )
           -- dump(tbl,"reqAddPoint---")
           self:parseData(tbl)
           local dict = CCDictionary:create()
           dict:setObject(CCString:create(activityId), "activityId")
           CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_DATA", dict)
          -- CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_RED_DOT",dict)
          
        end )

end




function FestivalActDrawSwordCtr:getData(actId)
    if self.actData[actId] then
        return self.actData[actId]
    end
    return nil
end
--排行榜
function FestivalActDrawSwordCtr:reqRank(activityId)
    utils.requestServer( 'festivalview.rank', 
    {{"activityId",CCString:create(activityId)}}, nil, function ( tbl )
        self:parseRank(tbl)
   
    end )
end
function FestivalActDrawSwordCtr:parseRank(tbl)
    if tbl.ranks then
      self.rankData = {}
       local para5 = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", tbl.infoDic.activityId, "para9")
      -- para5 = "list_1.png;list_12.png;list_13.png"
       local temp = string.split(para5,";")
       for i,v in ipairs( tbl.ranks) do
         local data = {}
         data.rank = tonumber(v.rank)
         data.pic = v.uInfo.pic
         data.picVer = tonumber(v.uInfo.picver)
         data.name = v.uInfo.name
         data.allianceName = v.uInfo.abbr or ""
         data.bg = temp[data.rank] or ""
         data.uid =  v.uInfo.uid
         data.count = v.count or ""
         data.itemId =  CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", tbl.infoDic.activityId, "para6")
         table.insert(self.rankData,data)
       end
    end
    CCSafeNotificationCenter:postNotification("FestivalActFireworksRank_refresh")
end

function FestivalActDrawSwordCtr:getRedDotNum( actId )
	-- body
  
    return 0
end




return FestivalActDrawSwordCtr