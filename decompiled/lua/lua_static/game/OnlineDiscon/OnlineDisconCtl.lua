--云蹦迪
local OnlineDisconCtl = class('OnlineDisconCtl')
local ccud = cc.UserDefault:getInstance()

local instance




function OnlineDisconCtl.getInstance()
    if not instance then 
        instance = OnlineDisconCtl.new() 
    end
    return instance
end

function OnlineDisconCtl:ctor() -- 这里需要读取表
    self.activityId = "57706"
    self.msgMapArr = {}
    self.rewardMap  = {}
    self:setDiscaonConfig()
end

--
function OnlineDisconCtl:isOpen()
    if isCrossServerNow() then return end
    if CCCommonUtilsForLua:isFunOpenByKey("desco_activity") == false then return end
     
    return true
end

function OnlineDisconCtl:getMusicConfig() --获取数据 

    if not self.musicConfig then 
      self.musicConfig   = {}
  
      local xmlData = CCCommonUtilsForLua:getGroupByKey("club_music")

      for _,v in pairs(xmlData) do 
        self.musicConfig[#self.musicConfig + 1] = v
     end 
    end 

    return self.musicConfig
    
end 



function OnlineDisconCtl:setDiscaonConfig() --获取数据 
    if not self.discaonConfig then 
        self.discaonConfig = {} 

        local  speedStr =   CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "bullet_screen", "k1")  --弹幕飞行速度
        local  speedArr = string.split(speedStr,";")
        self.discaonConfig.mBSpeedMin = tonumber(speedArr[1])
        self.discaonConfig.mBSpeedMax = tonumber(speedArr[2]) 

        
        local  viewStr =   CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "bullet_screen", "k2") --弹幕现实范围，暂时不用
        local  viewArr = string.split(viewStr,";")
        self.discaonConfig.mBViewMin = tonumber(viewArr[1])
        self.discaonConfig.mBViewMax = tonumber(viewArr[2]) 

        
        local  spineStr =   CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "bullet_screen", "k3") --spine间隔 
        local  spineArr = string.split(spineStr,"|")
        self.discaonConfig.mSetpX = tonumber(spineArr[1])
        self.discaonConfig.mSetpY = tonumber(spineArr[2]) 
        
        local  posStr =   CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "bullet_screen", "k4") --坐标偏移量
        local  posArr = string.split(posStr,"|")

        local  posXArr = string.split(posArr[1],";")
        local  posYArr = string.split(posArr[2],";")

        self.discaonConfig.posXmin = tonumber(posXArr[1])
        self.discaonConfig.posXmax = tonumber(posXArr[2]) 

        self.discaonConfig.posYmin = tonumber(posYArr[1])
        self.discaonConfig.posYmax = tonumber(posYArr[2]) 

        self.discaonConfig.requestTime = CCCommonUtilsForLua:call("getPropByIdGroup", "data_config", "bullet_screen", "requsetTime") --坐标偏移量
       
    end 

end 


function OnlineDisconCtl:getBarrageSpeed()
    
     return  math.random(self.discaonConfig.mBSpeedMin,self.discaonConfig.mBSpeedMax)
end 

function OnlineDisconCtl:getSpineSetp()
    return  self.discaonConfig.mSetpX, self.discaonConfig.mSetpY
end 

function OnlineDisconCtl:getSpineCheapPosX()

    return  math.random(self.discaonConfig.posXmin,self.discaonConfig.posXmax)
end 

function OnlineDisconCtl:getSpineCheapPosY()

    return  math.random(self.discaonConfig.posYmin,self.discaonConfig.posYmax)
end 

function OnlineDisconCtl:getRequestTime()

    return  tonumber(self.discaonConfig.requestTime) 
end 

function OnlineDisconCtl:getBarrageText()
     
    if not self.brrageText then 

        self.brrageText =   CCCommonUtilsForLua:getGroupByKey("club_text")
    end 
    
    return  self.brrageText
end 


function OnlineDisconCtl:requestDiscoExit(langId) --获取数据 

    utils.requestServer( 'disco.exit',nil, nil, function ( tbl )
       dump(tbl,"disco.exit")
	   gNotifierCenter:trigger("disco_disco_exit",tbl)
    end)
end 



function OnlineDisconCtl:openOnlineDisconView()
    
    if self:isOpen() then 
        
        local view = Drequire("game.OnlineDiscon.OnlineDisconView"):create()
        LogController:postEventLog("BI_CLUB_ENTER")
        PopupViewController:addPopupView(view)
    else 
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("102192"))
    end 
	
end 

-- users	sfsarray	进入的玩家列表
-- 					uid		string	玩家ID
-- 					name	string	玩家名字
-- 					serId	int	服务器ID
-- 					msgType int	消息类型	1进入房间，2退出房间，3发送消息
-- 					time    long	时间
-- 					country string	国家
-- 					langId  string	多语言ID
-- 					gender  byte	性别

-- 			msg		sfsarray	消息列表
-- 					同上
-- 			rewardNum	int		已经领取奖励次数
-- 			rewardMaxNum int	最大奖励次数

function OnlineDisconCtl:requestDiscoData(time) --获取数据 

    utils.requestServer( 'disco.data',{{"time",CCInteger:create(time)}}, nil, function ( tbl )
	   gNotifierCenter:trigger("disco_data_update",tbl)
    end)
end 

-- rewardArr	sfsarray	通用的奖励arr
-- 		领取奖励次数
-- 			rewardMaxNum int	最大奖励次数
function OnlineDisconCtl:requestDiscoReward() --获取	rewardNum	int		已经奖励

    utils.requestServer( 'disco.reward',nil, nil, function ( tbl )
     
       createTableFlyReward(tbl.rewardArr)
       LogController:postEventLog("BI_CLUB_REWARD")
	   gNotifierCenter:trigger("disco_disco_reward",tbl)
    end)
end 




function OnlineDisconCtl:requestDiscoSendMsg(langId,country) --获取数据 

    utils.requestServer( 'disco.sendMsg',{{"langId",CCString:create(langId)},{"country",CCString:create(country)}}, nil, function ( tbl )
       dump(tbl,"disco.sendMsg")
       LogController:postEventLog("BI_CLUB_TEXT")
	   gNotifierCenter:trigger("disco_disco_msg",tbl)
    end)
end 

function OnlineDisconCtl:requestDiscoExit() --获取数据 

    utils.requestServer( 'disco.exit',nil, nil, function ( tbl )
       dump(tbl,"disco.exit")
	   gNotifierCenter:trigger("disco_disco_exit",tbl)
    end)
end 


function OnlineDisconCtl:isViewPrompt()
     
    local now = os.time()
    local promptNum = 0
    local    timeData = ccud:getStringForKey("OnLineDiscon_Pormpt",now.."_"..promptNum)
    
    local  arr = string.split(timeData,"_")

    if   (not self:isToDay(tonumber(arr[1])))  then 
        return 2,arr
    end 
    
    if  tonumber(arr[2]) < 3 then 
        return 1,arr
    end 
    
    return -1,arr
end 
function OnlineDisconCtl:refreshPrompt(time,num)

    local    timeData = ccud:setStringForKey("OnLineDiscon_Pormpt",time.."_"..num)
    ccud:flush()
end 

function OnlineDisconCtl:isToDay(time) --获取数据 

    local  toDay = os.date("*t")
    local  secondOfToday = os.time({day = toDay.day,month = toDay.month,year = toDay.year, hour = 0 , minute = 0,second = 0})

    if time >= secondOfToday and  time < secondOfToday + 24 * 60 * 60 then 

        return true
    end 

    return false
end 


return OnlineDisconCtl