--主题导航 敦煌
local ThemeGuideKingCtl = class("ThemeGuideKingCtl")
local _ThemeGuideKingCtlInstance = nil


ThemeGuideKingCtl.LayerName  = { --各种路径跳转

    ThemeGuideKingView = "game.ThemeGuide.ThemeGuideKing.ThemeGuideKingView",
    ThemeGuideKingChoiceView = "game.ThemeGuide.ThemeGuideKing.ThemeGuideKingChoiceView",
    ThemeGuideKingDonateView = "game.ThemeGuide.ThemeGuideKing.ThemeGuideKingDonateView",
    ThemeGuideKingDialogueView = "game.ThemeGuide.ThemeGuideKing.ThemeGuideKingDialogueView",
    ThemeGuideRankView = "game.ThemeGuide.ThemeGuideKing.ThemeGuideRankView",
}


ThemeGuideKingCtl.TableKey = {

    npc_id = "npc_id", --npc id
    npc_score_show = "npc_score_show", --npc id
    
    guide_before_choice = "guide_before_choice",  --前置剧情
    guide_after_choice = "guide_after_choice",  --前置剧情

    score_show_base = "score_show_base",  --基础奖励
    npc_choice = "npc_choice", --剧情引导 名称 半身像 后续剧情
    npc_daily_chat_times = "npc_daily_chat_times", --每日对话次数
    npc_chat_score = "npc_chat_score", --对话积分
    npc_chat_first = "npc_chat_first", --顺序对话
    npc_chat_random = "npc_chat_random", --堆积引导
    donate_item_score = "donate_item_score", --捐献物品 单体
    npc_buff = "npc_buff", --加成
    daily_reward_total = "daily_reward_total", --每日奖励


    -- 服务器不用
    mail = "mail", 
    globalReward_not_top = "globalReward_not_top", 
    globalMail = "globalMail",
    globalReward = "globalReward", 
    maxRankGlobal = "maxRankGlobal", 
    pageSize = "pageSize",
}

function ThemeGuideKingCtl.getInstance()
    if not _ThemeGuideKingCtlInstance then
        _ThemeGuideKingCtlInstance = ThemeGuideKingCtl.new()
    end
    return _ThemeGuideKingCtlInstance
end
function ThemeGuideKingCtl:ctor()
    self.m_ThemeId  = "57699"
    self.npcId = ""
    self.currentChatNum = 0
    self:getMainConfig()
end


function ThemeGuideKingCtl:getMainConfig()  --获得主题活动表哥
    if self.mainConfig then
        return self.mainConfig
    end
    self.mainConfig = {}
    local _xmlData = luaXmlController:getGroupByKey("luaxml_activity_theme_score_competition")
    
    
    if _xmlData then 
      
     for k, v in pairs(_xmlData) do
        -- body
        self.mainConfig[v.name] = v 
     end
    end 
    --页表
    return self.mainConfig 
end

function ThemeGuideKingCtl:getHeroScoreData()
    
    if self.heroScoreData then 
        return  self.heroScoreData
    end 
    
    self.heroScoreData = {}

    local tbl = self:getMainConfig()[self.TableKey.npc_score_show]
    local npcIds = self:getHeroId()

    for index = 1,#npcIds  do 
        local key = npcIds[index]
        local tbls =  string.split( tbl[key],";")    
        local  hero = {}
        hero.name = tbls[1]
        hero.pic  = tbls[2] 
        self.heroScoreData[key] = hero 
    end 
    
    return self.heroScoreData
    
end 

function ThemeGuideKingCtl:getNpcBuff(key)
    
    if self.npcBuff then
        -- body
        return self.npcBuff[key]
    end

    self.npcBuff = self:getMainConfig()[self.TableKey.npc_buff]

    return self.npcBuff[key]

end

function ThemeGuideKingCtl:getScoreMax()
    
     if self.score_show_base then 
        return self.score_show_base
     end 

     self.score_show_base =  tonumber(self:getMainConfig()[self.TableKey.score_show_base]["k1"])
    return   self.score_show_base

end 


function ThemeGuideKingCtl:getChatScore()

    if self.npc_chat_score then
        -- body
        return self.npc_chat_score
    end

    self.npc_chat_score = self:getMainConfig()[self.TableKey.npc_chat_score]

    return self.npc_chat_score
end 
    
function ThemeGuideKingCtl:getBeforeGuide()
   
   local mainConfig = self:getMainConfig()

   return  mainConfig[self.TableKey.guide_before_choice]["k1"]
end 

function ThemeGuideKingCtl:getChatTimes()
    
    return  self:getMainConfig()[self.TableKey.npc_daily_chat_times]["k1"]
 end 

 
function ThemeGuideKingCtl:getHeroId(index)

    if self.heroIds then 
        return  index and   self.heroIds[index] or self.heroIds
    end 
    
    local tbl = self:getMainConfig()[self.TableKey.npc_id]["k1"]
    self.heroIds = string.split(tbl,";")

    return index and  self.heroIds[index] or self.heroIds
end 

function ThemeGuideKingCtl:getChoiceData()
    

    if self.heroChoiceData then 
        return self.heroChoiceData
    end 

    self.heroChoiceData = {}
    local tbl = self:getMainConfig()[self.TableKey.npc_choice]
    local npcIds = self:getHeroId()

    for index = 1,#npcIds  do 
        local key = npcIds[index]
        local tbls =  string.split(tbl[key],";")    
        local  hero = {}
        hero.name = tbls[1]
        hero.pic  = tbls[2] 
        hero.des =  tbls[3]
        self.heroChoiceData[key] = hero 
    end 
    
    return self.heroChoiceData
end 




function ThemeGuideKingCtl:getAfterChoice()
    
    local tbl = self:getMainConfig()[self.TableKey.guide_after_choice]
    local npcIds = self:getHeroId()
    local rTbl = {}
    for index = 1,#npcIds  do 
        local key = npcIds[index]
        rTbl[key] =  tbl[key]
    end 
    
    return rTbl
end 


function ThemeGuideKingCtl:getChatFirst()
    
    if self.chatFirst then return self.chatFirst end 
    local tbl = self:getMainConfig()[self.TableKey.npc_chat_first]
    local npcIds = self:getHeroId()
    self.chatFirst = {}
    for index = 1,#npcIds  do 
        local key = npcIds[index]

        local chats = string.split(tbl[key],";")
        self.chatFirst[key] = chats
    end 
    
    return self.chatFirst
end 


function ThemeGuideKingCtl:getChatRandom()
    
    if self.chatRandom then return self.chatRandom end 
    local tbl = self:getMainConfig()[self.TableKey.npc_chat_random]
    local npcIds = self:getHeroId()
    self.chatRandom = {}
    for index = 1,#npcIds  do 
        local key = npcIds[index]

        local chats = string.split(tbl[key],";")
        self.chatRandom[key] = chats
    end 
    
    return self.chatRandom
end 

function ThemeGuideKingCtl:getDonateItems()
   
    if self.donateItems then return self.donateItems end 
    local str = self:getMainConfig()[self.TableKey.donate_item_score]["k1"]
    
    local  tbls = string.split(str,"|")
    self.donateItems = {}
    for k, v in pairs(tbls) do
        -- body
        local tbl1 =  string.split(v,";")
        local item = {}
        item.itemId = tbl1[1]
        item.num = tonumber(tbl1[2])
        self.donateItems[#self.donateItems + 1] = item
    end

    return self.donateItems

end 

function ThemeGuideKingCtl:setChatSave(npcId, chatId)

    local keyName =  PlayerInfoController:getUid().."_ThemeGuideKingChatId".."_"..npcId
    cc.UserDefault:getInstance():setStringForKey(keyName, chatId)
    cc.UserDefault:getInstance():flush()
end

function ThemeGuideKingCtl:getChatSave(npcId)

    local keyName =  PlayerInfoController:getUid().."_ThemeGuideKingChatId".."_"..npcId
    return  cc.UserDefault:getInstance():getStringForKey(keyName, "")
    
end

function ThemeGuideKingCtl:getChatId(npcId,nowId) -- 这里可检测次数 
   
    local chatId = self:getChatSave(npcId)
    local chats  = self:getChatFirst()
    local npcChats = chats[npcId]
    
    if chatId == "" then 
        self:setChatSave(npcId,npcChats[1])
        return  npcChats[1]
    end 

    if  npcChats[#npcChats] ~= chatId then 

        for index =  1 ,#npcChats do
             
            if npcChats[index] == chatId  then
                -- body
                self:setChatSave(npcId,npcChats[index+1])
                return npcChats[index+1]
            end
        end
    end 
    
    local  randomChat = self:getChatRandom()
    local randomNcChats = randomChat[npcId]
    

    local _randoms = {}
    for  index = 1,#randomNcChats do
        if randomNcChats[index] ~= nowId then 
          
            _randoms[#_randoms+1] = randomNcChats[index]
        end 
    end 

    local index = math.random(1,#_randoms)
    return  _randoms[index]
end 

function ThemeGuideKingCtl:isOpenNotFly( ... )
    if isCrossServerNow() then return end
    local open =  ActivityController.getInstance():isOpenWelfareByKey(self.m_ThemeId,'activity_theme_score_competition')
     
    if  not  open  then 
        return false 
    end

    return true
end

function ThemeGuideKingCtl:isOpen( ... )
    if isCrossServerNow() then return end
    local open =  ActivityController.getInstance():isOpenWelfareByKey(self.m_ThemeId,'activity_theme_score_competition')
     
    if  not  open  then 
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("168108"))
        return false 
    end

    return true
end


function ThemeGuideKingCtl:requestRedData()
   
    if not self:isOpenNotFly() then
        -- body
        return 
    end
    self:requestTGKDonationview()
end 

function ThemeGuideKingCtl:isVisibleRed()
    

    
    if not self.m_curData then

        self:requestRedData()

        return  false 
    end
   

    local timesMax = tonumber(self:getChatTimes()) 
    local curTimes = tonumber(self.m_curData.curNum or timesMax)

    local  isRed = false 
    if curTimes < timesMax  then
        -- body
        isRed = true 
    end
    local tabls =  self:getProgressData()

    if tabls and #tabls > 0 then
        -- body
        for index = 1 ,#tabls do
            if tabls[index].state == "2" then 
                isRed = true 
            end 
        end
    end

    return isRed
end 

----主UI ICON----
function ThemeGuideKingCtl:showPopView()   
    
    if not self:isOpen() then
        -- body
        return 
    end
   self:openViewByName(1,self.LayerName.ThemeGuideKingView)
end


function ThemeGuideKingCtl:setCommonStorage(key,id,state)
    local keyName =  PlayerInfoController:getUid().."_"..key.."_"..id
    cc.UserDefault:getInstance():setBoolForKey(keyName, state) 
    cc.UserDefault:getInstance():flush()
end 


function ThemeGuideKingCtl:getCommonStorage(key,id,state)
    local keyName =  PlayerInfoController:getUid().."_"..key.."_"..id
    return   cc.UserDefault:getInstance():getBoolForKey(keyName, state) 

end 

function ThemeGuideKingCtl:isTimeOver()
    
    return false 
end 
--获得数据状态
function ThemeGuideKingCtl:getConfigState(config)
    --0 未开始 1 进行中 2 已结束
	local now = getTimeStamp()
	local startTime = self:getTime(config.startTime)
	local endTime = config["endTime"] and self:getTime(config["endTime"])
  
	if now < startTime then
        --没开始
        return 0,startTime
    elseif now < endTime or endTime == nil then
        --1 进行中
        return 1,endTime
    else
        --2 已结束
        return 2
    end
end




function ThemeGuideKingCtl:getTime(strDate)
	--时间格式 2022-01-17-00-00
	-- os.time(table)得到格林尼治时间为1970.01.01-00：00：00时本时区的时间(北京为8点)到本时区table时刻，经过的秒数
	local date = string.split(strDate,"-")
	local time = os.time({ year = tonumber(date[1]),  month =  tonumber(date[2]),  day = tonumber(date[3]), 
	hour =  tonumber(date[4] or 0), min =  tonumber(date[5] or 0), sec =  tonumber(date[6] or 0) })
	local zone = os.difftime(os.time(), os.time(os.date("!*t", os.time())))--时差
	return time + zone
end

function  ThemeGuideKingCtl:openViewByName(type,path,data)

    local view = Drequire(path):create(data)

    if type == 1 then
        -- body、
        PopupViewController:addPopupInView(view)
    elseif type == 2 then 
        PopupViewController:addPopupView(view)
    end
	

end 

function ThemeGuideKingCtl:getIndexByHeroId(heroId)
    -- body
    local heroids =  ThemeGuideKingCtl:getHeroId()


    for index = 1,#heroids do
        if heroids[index] == heroId then
            -- body
            return index
        end
    end

    return 1
end

function ThemeGuideKingCtl:getActityName()

    local name = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",  self.m_ThemeId,"name")
    
    return name or "684593"
end 

function ThemeGuideKingCtl:getFinishTime()
    local para4 = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",  self.m_ThemeId,"para1")
    
    if not para4 then
        -- body
        return 0
    end
    return self:getTime(para4)
end

function ThemeGuideKingCtl:GetNextDayZeroTimestamp(time)
    --获得当前的时间
    local timeStamp = time
    if not timeStamp then
        timeStamp = os.time()
    end
    --获得时间格式
    local formatTime = os.date("*t", timeStamp)
    formatTime.hour = 23
    formatTime.min = 59
    formatTime.sec = 59
    --获得第二天零点的时间戳
    local nextTimestamp = os.time(formatTime) + 1
    return nextTimestamp
end

function ThemeGuideKingCtl:requestTGKData() -- 主页面的比分刷新
    -- body

    utils.requestServer( 'theme_activity_score_competition.data', 
    {}, nil, function ( tbl )
        self.netNpcData = tbl	
        self.npcId = tbl.npcId
        gNotifierCenter:trigger("msg_TGKScoreData",tbl)
    end ,nil)
end



function ThemeGuideKingCtl:requestTGKAcceptboxreward() -- 避免发多个的总请求
    -- body

    utils.requestServer( 'theme_activity_score_competition.acceptboxreward', 
    {}, nil, function ( tbl )
        createTableFlyReward(tbl.rewardArr)
        self:requestThemenData()
      --  gNotifierCenter:trigger(Events.ThemeGuideOnPower)
    end ,nil)
end


function ThemeGuideKingCtl:getProgressData()  --magicPetRank.acceptboxreward
    if not self.m_curData then
        return
    end
    assert(self.m_curData.index2Score)
    assert(self.m_curData.index2Reward)
    return utils.parseBoxProgressData(self.m_curData,self.m_curData.process,function ( boxInfo )
        utils.requestServer("theme_activity_score_competition.acceptboxreward",
        {{"boxIndex",CCInteger:create(boxInfo._boxIndex__)}},nil,function ( tbl )
            if tbl.infoDic and tbl.infoDic.boxIndex then
                self.m_curData = self.m_curData or {}
                if string.isNilOrEmpty(self.m_curData.processBoxStr) then
                    self.m_curData.processBoxStr = tostring(tbl.infoDic.boxIndex)
                else
                    self.m_curData.processBoxStr = string.format("%s;%s",self.m_curData.processBoxStr,tbl.infoDic.boxIndex)
                end
            end
            createTableFlyReward(tbl.rewardArray)
        end)
    end,"index2Score","index2Reward","processBoxStr",nil,{disable_number_unit=true})
end


function ThemeGuideKingCtl:requestTGKDonationview() -- 避免发多个的总请求
    -- body

    utils.requestServer('theme_activity_score_competition.donation_view', 
    {}, nil, function ( tbl )
       -- tbl.activityEndTime
       self.m_curData = {}
       self.m_curData = tbl 
       self.currentChatNum = tonumber(tbl.curNum) 
       gNotifierCenter:trigger("msg_updateAcceptboxreward")
       gNotifierCenter:trigger("MSG_UPDATE_RED")
       --tbl.hasSign
    end ,nil)
end




function ThemeGuideKingCtl:requestTGKNpcchat(npcId) -- 避免发多个的总请求
    -- body

    utils.requestServer('theme_activity_score_competition.npcchat', 
    {{"npcId",CCString:create(npcId)}}, nil, function ( tbl )
       
       self.currentChatNum = tonumber(tbl.curNum) 
       gNotifierCenter:trigger("msg_updateNpcChat",tbl)

    end ,nil)
end

function ThemeGuideKingCtl:requestTGKNpcChose(npcId) -- 避免发多个的总请求
    -- body
    local index = self:getIndexByHeroId(npcId)
    local _npcId = npcId
    utils.requestServer('theme_activity_score_competition.choose', 


    {{"npc",CCString:create(npcId)}}, nil, function ( tbl )
       -- tbl.activityEndTime
       --这里转ui
       self.npcId = _npcId
       ThemeGuideKingCtl:openViewByName(1,ThemeGuideKingCtl.LayerName.ThemeGuideKingDonateView,index)
    end ,nil)
end


function ThemeGuideKingCtl:requestTGKDonation(donation,npcId) -- 避免发多个的总请求
    -- body

    utils.requestServer('theme_activity_score_competition.donation', 
    {{"donation",CCString:create(donation)},{"npc",CCString:create(npcId)}}, nil, function ( tbl )
       -- tbl.activityEndTime
       self.m_curData = {}
       self.m_curData = tbl 
       gNotifierCenter:trigger("msg_updateAcceptboxreward")
       gNotifierCenter:trigger("msg_TGKDonation",tbl)
       gNotifierCenter:trigger("MSG_UPDATE_RED")
       --tbl.hasSign
    end ,nil)
end

return ThemeGuideKingCtl
