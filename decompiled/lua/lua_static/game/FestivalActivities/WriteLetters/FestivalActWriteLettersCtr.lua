local FestivalActWriteLettersCtr = class("FestivalActWriteLettersCtr")

-----------------------消息协议-----------------------------
---领奖协议
local  FestivalActWriteLettersAllianceCmd = class("FestivalActWriteLettersAllianceCmd", LuaCommandBase)
function FestivalActWriteLettersAllianceCmd.create(allianceId)
    local ret = FestivalActWriteLettersAllianceCmd.new(allianceId)
    ret:initWithName("al.rank") 
   
    ret:putParam("allianceId", CCString:create(allianceId))  
    
    ret:send()
end

function FestivalActWriteLettersAllianceCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then       
        return tbl
    end
   
    FestivalActWriteLettersCtr.getInstance():parseAllianceData(tbl)
    return true
end


local  FestivalActWriteLettersFriendCmd = class("FestivalActWriteLettersFriendCmd", LuaCommandBase)
function FestivalActWriteLettersFriendCmd.create()
 
    local ret = FestivalActWriteLettersFriendCmd.new()
    ret:initWithName("contact.get")
  
    
    ret:send()
end

function FestivalActWriteLettersFriendCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then       
        return tbl
    end
   
    FestivalActWriteLettersCtr.getInstance():parseFriendData(tbl)
    return true
end

----写信协议
local  FestivalActWriteLettersWriteCmd = class("FestivalActWriteLettersWriteCmd", LuaCommandBase)
function FestivalActWriteLettersWriteCmd.create(toUserId,contents,rewardId,title,activityId)

    local ret = FestivalActWriteLettersWriteCmd.new()
   
    ret:initWithName("festivalview.data2")
    ret:putParam("toUserId", CCString:create(toUserId))  
    ret:putParam("contents", CCString:create(contents))  
    ret:putParam("rewardId", CCString:create(rewardId))  
    ret:putParam("title", CCString:create(title)) 
    ret:putParam("activityId",CCString:create(activityId) )
    ret:send()
end

function FestivalActWriteLettersWriteCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then       
        return tbl
    end
    LuaController:flyHint("","",getLang("681396"))
    FestivalActWriteLettersCtr.getInstance():parseWriteData(tbl)
    return true
end

---搜索联系人
local  FestivalActWriteLettersExploreCmd = class("FestivalActWriteLettersExploreCmd", LuaCommandBase)
function FestivalActWriteLettersExploreCmd.create(name,callback)
 
    local ret = FestivalActWriteLettersExploreCmd.new()
    ret:initWithName("search.user.byname")
    ret:putParam("name", CCString:create(name))  
    ret.callback = callback
    ret:send()
end

function FestivalActWriteLettersExploreCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then       
        return tbl
    end   
    FestivalActWriteLettersCtr.getInstance():parseExploreData(tbl)

    if  self.callback then
         self.callback(tbl)
    end
    return true
end


---信件列表
local  FestivalActWriteLettersListCmd = class("FestivalActWriteLettersListCmd", LuaCommandBase)
function FestivalActWriteLettersListCmd.create(activityId)
 
    local ret = FestivalActWriteLettersListCmd.new()
    ret:initWithName("festivalview.data3")
    ret:putParam("activityId", CCString:create(activityId))  
   
    ret:send()
end

function FestivalActWriteLettersListCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then       
        return tbl
    end
   
    FestivalActWriteLettersCtr.getInstance():parseListData(tbl)
    return true
end

---- 收取信件奖励
local  FestivalActWriteLettersListGetRewadCmd = class("FestivalActWriteLettersListGetRewadCmd", LuaCommandBase)
function FestivalActWriteLettersListGetRewadCmd.create(letterId,activityId)
   
    local ret = FestivalActWriteLettersListGetRewadCmd.new()
    ret:initWithName("festivalview.otherdata")
    ret:putParam("letterId", CCString:create(letterId))  
    ret:putParam("activityId", CCString:create(activityId))  
    ret:send()
end

function FestivalActWriteLettersListGetRewadCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then       
        return tbl
    end
   
    FestivalActWriteLettersCtr.getInstance():parseListGetRewadData(tbl)
    return true
end


---- 收取宝箱奖励
local  FestivalActWriteLettersGetBoxRewadCmd = class("FestivalActWriteLettersGetBoxRewadCmd", LuaCommandBase)
function FestivalActWriteLettersGetBoxRewadCmd.create(activityId)
 
    local ret = FestivalActWriteLettersGetBoxRewadCmd.new(activityId)
    ret:initWithName("festivalview.data1")
    ret:putParam("activityId", CCString:create(activityId))  
    ret:send()
end

function FestivalActWriteLettersGetBoxRewadCmd:handleReceive(dict)
    local tbl = self:parseMsg(dict)
    if type(tbl) == "boolean" then       
        return tbl
    end
   
    FestivalActWriteLettersCtr.getInstance():parseGetBoxRewadData(tbl)
    return true
end



-----------------------消息协议-end----------------------------



local   FestivalActWriteLettersInstance =  FestivalActWriteLettersInstance or nil
function FestivalActWriteLettersCtr.getInstance()
	if  FestivalActWriteLettersInstance == nil then
		 FestivalActWriteLettersInstance = FestivalActWriteLettersCtr.new()
	end
	return FestivalActWriteLettersInstance
end
function FestivalActWriteLettersCtr.purge()
    FestivalActWriteLettersInstance = nil
end
local contactType = {
    CONTACT_TYPE_FRIEND = 1,--好友
    CONTACT_TYPE_ALLIANCE = 2,--联盟成员
    CONTACT_TYPE_RECENT = 3--最近联系人
}

function FestivalActWriteLettersCtr:ctor()
        self.actId = "57467"
        

        self.descs ={}
        self.descs = string.split(CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",  self.actId,"para2"),";")
        --self.descs ={"670573","670573","670573"}

        self:resetWriteLettersDefault()
          
        self.rewards = {}
        self.letterList = {}
        self.dailyWriteLimit = 0
        self.redNum = 0 
        self.dailyWrite = 0
        self.awards = {}

        ---信箱上限
        self.lettersLimit = 0 
        

        
      --最近联系人
        self.contactsPlayer = {}  
        self.contactsTitle = {}
         
        self.dailyRead = 0      -- 今日收到信数量
        self.dailyReadLimit = 0 -- 今日收信上限


       
         
       
         
      -- dump(self.contactsTitle,"self.contactsTitle----")
        --dump(self.contactsPlayer,"self.contactsPlayer----",10)
       
end
function FestivalActWriteLettersCtr:refreshRecentContact()
   local recentContactStr  =  GlobalData:call("shared"):call("getRecentContactListData",20)
      if recentContactStr and recentContactStr ~= "" then
           local json = require("CommonLib.dkjson")
            local data =  json.decode(recentContactStr) 
            self.contactsPlayer[contactType.CONTACT_TYPE_RECENT] ={}
            if data and #data > 0 then
                for i,v in ipairs(data) do
                    local contact = {}
                    contact.uid = v.userId
                    contact.name = v.userName
                    contact.headPicUrl = v.headPicUrl
                    contact.union = v.allianceShortName == nil and "" or v.allianceShortName


                     --分成4个一组
                    local index = math.floor((i-1)/4 +1)
                    if self.contactsPlayer[contactType.CONTACT_TYPE_RECENT][index] == nil then
                        self.contactsPlayer[contactType.CONTACT_TYPE_RECENT][index] = {}
                    end
                    table.insert(self.contactsPlayer[contactType.CONTACT_TYPE_RECENT][index],contact)  
                end 
               
            end

      end
        

end

function FestivalActWriteLettersCtr:resetWriteLettersDefault( ... )
  -- body
      self.curContactType = 3
      self.curContactUid =""
      self.curContactName = ""
      self.curDescIndex = 1
      self.curRewardIndex = 1

end
function FestivalActWriteLettersCtr:refreshContactData( ... )
  -- body
   self.curContactUid  = ""
   self.contactsList = {}

   for i= contactType.CONTACT_TYPE_FRIEND,contactType.CONTACT_TYPE_RECENT do
       local contactTitle = {}

       local title = {"681386","681387","681388"}
       contactTitle.title = title[i]
        contactTitle.titleType = i

        table.insert(  self.contactsList ,contactTitle)
    end    
   
   
   if self.curContactType > 0 and  self.curContactType < 4 then
       local startIndex = self.curContactType +1
       if  self.contactsPlayer[self.curContactType] and #self.contactsPlayer[self.curContactType] > 0 then
           for i,v in ipairs(self.contactsPlayer[self.curContactType]) do
               table.insert(self.contactsList,startIndex,v)
               startIndex = startIndex + 1
           end
       end

   end
   
 
    CCSafeNotificationCenter:postNotification("FestivalActWriteLettersContactsCell_touch")

end
function FestivalActWriteLettersCtr:reqData( ... )
  -- body
    utils.requestServer( "festivalview.data", 
    {{"activityId", CCString:create(self.actId)}}, nil, function ( tbl )
      self:parseData(tbl)
    end )
end
function FestivalActWriteLettersCtr:parseData(tbl)
     self.rewards = {}
     if tbl.rewardKey and #tbl.rewardKey then
        for i=1,#tbl.rewardKey do
            local rewardId = tbl.rewardKey[i]
            if tbl[rewardId] and #tbl[rewardId] > 0 then                
                  local data = {}
                  data.rewardId = rewardId
                  data.items  ={}
                 for j,reward in ipairs(tbl[rewardId]) do
                    local item = {}
                    item.itemId = reward.value.id or reward.value.itemId
                    item.num = reward.value.num or reward.value.itemNum
                    item.quiz = true
                     table.insert( data.items,item)
                 end
                 table.insert( self.rewards,data)
                

             end
           
        end
     
     end

     ---进度

   self.awards = {}
    if tbl.checkinReward and #tbl.checkinReward > 0 then
      local rewardDays = tbl.dailyCheckinReward == "0" and (tonumber(tbl.rewardedDays))  or  (tonumber(tbl.rewardedDays)+1)
         for i=1,#tbl.checkinReward do
            local data = {}
            data.reward = tbl.checkinReward[i]
            data.index = i
            data.target = i
            
            if rewardDays > i  then
                data.gained = true
            end
            if rewardDays == i and tbl.dailyCheckinReward == "0" then

                data.gained = true
            end

            if tbl.specialItem then
              local special = string.split(tbl.specialItem,";")
               data.specialItem =  special[i]
            end
           
            table.insert( self.awards,data)
         end
          self.pro = rewardDays
       
    end 
    self.dailyCheckinReward = tbl.dailyCheckinReward and tonumber(tbl.dailyCheckinReward) or -1
    
    

    
     self.lettersLimit = tonumber(tbl.maxRead)

     self.dailyWriteLimit = tonumber(tbl.dailyWriteLimit)
     self.dailyWrite = tonumber(tbl.dailyWrite)
     self.redNum = tonumber(tbl.availableRewardSize) 
     self.dailyWrite = tonumber(tbl.dailyWrite)
     self.dailyRead = tonumber(tbl.dailyRead) or 0
     self.dailyReadLimit = tonumber(tbl.dailyReadLimit) or 0
      CCSafeNotificationCenter:postNotification("FestivalActWriteLettersNode_refresh")

      local dict = CCDictionary:create()
      dict:setObject(CCString:create( self.actId), "activityId")
      CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_RED_DOT",dict) 


end

function FestivalActWriteLettersCtr:getRedDotNum( actId )
    -- body
    if self.dailyCheckinReward and self.dailyCheckinReward == 1 then
        return 1 + self.redNum
    end
    return self.redNum
end

function FestivalActWriteLettersCtr:reqAllianceData( ... )
  -- body

    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    if playerInfo:call("isInAlliance")  then
        FestivalActWriteLettersAllianceCmd.create(playerInfo:call("getAllianceId"))
    end
   

end

function FestivalActWriteLettersCtr:parseAllianceData(tbl)

    dump(tbl,"parseAllianceData-----")
  
    self:createContactsData(contactType.CONTACT_TYPE_ALLIANCE,tbl.list)
      CCSafeNotificationCenter:postNotification("FestivalActWriteLettersContacts_refresh")


end

function FestivalActWriteLettersCtr:reqFriendData( ... )
  -- body
  
    FestivalActWriteLettersFriendCmd.create()
end

function  FestivalActWriteLettersCtr:parseFriendData( tbl )
  -- body
   --dump(tbl,"parseFriendData-----")
   self:createContactsData(contactType.CONTACT_TYPE_FRIEND,tbl.contactList)
     CCSafeNotificationCenter:postNotification("FestivalActWriteLettersContacts_refresh")


end
function FestivalActWriteLettersCtr:createContactsData(index ,data)
  -- body
     self.contactsPlayer[index] = {}
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local myUid = playerInfo == nil and "" or  playerInfo:getProperty("uid")
      local count = 1
      if  data and  #data > 0 then
          for i,v in ipairs(data) do
              if v.uid ~= "" and myUid ~= v.uid then
                  local  contact  = {}              
                   contact.uid = v.uid
                   contact.pic = v.pic
                   contact.picVer = v.picVer
                   contact.union = v.allianceName ~= nil and  v.allianceName or ""
                   contact.name = v.name

                    local index1 = math.floor((count-1)/4 +1)
                    if self.contactsPlayer[index][index1] == nil then
                        self.contactsPlayer[index][index1] = {}
                    end
                    table.insert(self.contactsPlayer[index][index1],contact)  
                    count = count + 1
              end
              
              
           
          end
      end
     

end

function FestivalActWriteLettersCtr:reqWriteLetters( toUserId,contents,rewardId,title )
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
    local myUid = playerInfo == nil and "" or  playerInfo:getProperty("uid")
     if toUserId == myUid then
          LuaController:flyHint("","",getLang("110231"))
        return
     end

      FestivalActWriteLettersWriteCmd.create(toUserId,contents,rewardId,title,self.actId)
end
function FestivalActWriteLettersCtr:parseWriteData( tbl )
  -- body

    self.dailyWrite = self.dailyWrite + 1
    CCSafeNotificationCenter:postNotification("FestivalActWriteLettersWriteView_refresh")   
    CCSafeNotificationCenter:postNotification("FestivalActWriteLettersNode_refresh")
                                
end
function FestivalActWriteLettersCtr:reqListData( ... )
  -- body
    FestivalActWriteLettersListCmd.create(self.actId)
end
function FestivalActWriteLettersCtr:parseListData(tbl)
    --dump(tbl,"parseListData-----",10)
   self.letterList = {}
   self.redNum = 0
   if tbl.letterList and #tbl.letterList then
       for i,v in ipairs(tbl.letterList) do
          local data = {}
          local type =  tonumber(v.type)
          data.type = type
          data.name =  type == 1 and getLang(v.fromName) or  v.fromUserData.name
          data.contents =  v.contents
          if type == 1 then
             local content = string.split(v.contents,"|")
             if #content == 1 then
                  data.contents = getLang(content[1])
             elseif  #content > 1 then
              local time = getTimeStamp() - tonumber(content[2])/1000 
                 data.contents = getLang(content[1],math.floor(time/3600/24),content[3],content[4])
             end
             
          end
          data.createTime = tonumber(v.createTime)
          data.title = type == 1 and getLang(v.title) or v.title
          data.rewardData = v.rewardData
          data.status = tonumber(v.status)
          data.pic = v.fromUserData and v.fromUserData.pic or ""
          data.picVer = v.fromUserData and v.fromUserData.picVer or ""
          data.letterId = v.uid
          data.uid = type == 1 and 0 or  v.fromUserData.uid
          if data.status == 0 then
            self.redNum = self.redNum + 1
          end
         table.insert(self.letterList,data)
       end  

      self:sortLetterList()  
   end

    CCSafeNotificationCenter:postNotification("FestivalActWriteLettersNode_refresh")
    CCSafeNotificationCenter:postNotification("FestivalActWriteLettersListView_refresh")   
    local dict = CCDictionary:create()
    dict:setObject(CCString:create( self.actId), "activityId")
    CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_RED_DOT",dict) 
    
    
end
function FestivalActWriteLettersCtr:sortLetterList( ... )
  -- body
      table.sort(self.letterList,function ( a,b )
         -- body
          if a.status == b.status then
             return a.createTime > b.createTime
          else
             return a.status < b.status
          end
          
       end)

end
function FestivalActWriteLettersCtr:reqListGetRewad( letterId )
  -- body

   FestivalActWriteLettersListGetRewadCmd.create(letterId,self.actId)
end
function FestivalActWriteLettersCtr:parseListGetRewadData(tbl)
    --dump(tbl,"parseListGetRewadData-----")
    if tbl.rewardData then
        local allRewards = {}
        for k, v in pairs(tbl.rewardData) do
            allRewards[#allRewards + 1] = v
        end
        createTableFlyReward(allRewards)
    end

    --更新状态
    for i,v in ipairs( self.letterList) do
         if tbl.infoDic.letterId == v.letterId then
              v.status = 1
              self.redNum = math.max(0, self.redNum - 1)

              --排序
               self:sortLetterList()  
             CCSafeNotificationCenter:postNotification("FestivalActWriteLettersListView_refresh") 
             CCSafeNotificationCenter:postNotification("FestivalActWriteLettersNode_refresh")   
            break
          end

    end

    local dict = CCDictionary:create()
    dict:setObject(CCString:create( self.actId), "activityId")
    CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_RED_DOT",dict) 
     
end

function FestivalActWriteLettersCtr:reqBoxReward()
  -- body
 
  FestivalActWriteLettersGetBoxRewadCmd.create(self.actId)
end

function FestivalActWriteLettersCtr:parseGetBoxRewadData(tbl)
      --dump(tbl,"parseGetBoxRewardData-------")

      if tbl.rewardData then
        local allRewards = {}
        for k, v in pairs(tbl.rewardData) do
            allRewards[#allRewards + 1] = v
        end
        createTableFlyReward(allRewards)
        
        if self.awards[self.pro] then
            self.awards[self.pro].gained = true
        end
        
      end 
      
      self.dailyCheckinReward = 0
     
      local dict = CCDictionary:create()
      dict:setObject(CCString:create( self.actId), "activityId")
      CCSafeNotificationCenter:postNotification("MSG_FESTIVAL_ACTIVITIES_RED_DOT",dict) 

    

      --CCSafeNotificationCenter:postNotification("FestivalActWriteLettersNode_refresh")   
    


       
end
function FestivalActWriteLettersCtr:reqExplore( name ,callback)
  -- body
   local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
   local myName = playerInfo == nil and "" or  playerInfo:getProperty("name")
   if myName == name then
          LuaController:flyHint("","",getLang("110231"))
        return
   end

   FestivalActWriteLettersExploreCmd.create(name,callback)

end
function FestivalActWriteLettersCtr:parseExploreData( tbl )
  -- body
  --dump(tbl,"parseExploreData-----")
   
   if tbl.userData then
       self.curContactUid = tbl.userData.uid 
      self.curContactName = tbl.userData.name
      CCSafeNotificationCenter:postNotification("FestivalActWriteLettersWriteView_refresh")  
   else
      LuaController:flyHint("","",getLang("101001"))
   end
   

end

---------------------------

-- 必须实现的函数，依赖返回的值来判定是否开启
function FestivalActWriteLettersCtr:checkOpen()
    local entrance = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "entrance")
    if not isCrossServerNow() and CCCommonUtilsForLua:isFunOpenByKey('thanksgiving_letter') and entrance == '1'
    and ActivityController.getInstance():isActivityOpenWithTime( self.actId) then 
        return true
    end
    return false
end
  
-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function FestivalActWriteLettersCtr:getTipsCount()
    return  0
end
  
-- 必须实现的函数，创建对应页面
function FestivalActWriteLettersCtr:createView(viewSize)
    local ccb_ui = "game.FestivalActivities.WriteLetters.FestivalActWriteLettersNewNode_ui"
    local view = Drequire("game.FestivalActivities.WriteLetters.FestivalActWriteLettersNode"):create(self.actId, ccb_ui, viewSize)
    return view
end
  
-- 必须实现的函数
function FestivalActWriteLettersCtr:getObjName()
    local nameStr = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.actId, "name")
    if string.isNilOrEmpty(nameStr) then
        nameStr = "681423"
    end
    return getLang(nameStr)
end
  
-- 必须实现的函数
function FestivalActWriteLettersCtr:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName","WriteLetters_face")
    local icon = "writeLetters_icon.png"
    local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(icon)
    return tpic
end


return FestivalActWriteLettersCtr
