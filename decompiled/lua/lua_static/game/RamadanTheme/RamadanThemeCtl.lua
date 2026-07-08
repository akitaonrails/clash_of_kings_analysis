--主题导航 敦煌
local RamadanThemeCtl = class("RamadanThemeCtl")
local _RamadanThemeCtlInstance = nil

 local  jumpTable = {}


 jumpTable["1"] = function () 
    require("game.activity.FiveDragonsBlessing.FiveDragonsBlessingMgr").getInstance():showView()
   -- ActivityController.getInstance():openActUI("57693") 
end 
 jumpTable["2"] = function () 	CCCommonUtilsForLua.jumpToTarget("117","CarnivalPictureBook") end
jumpTable["3"] = function () 
    require('game.activity.NewYearDinner.NewYearDinnerController'):getInstance():openMainView()
end
 jumpTable["4"] = function () require("game.activity.NewYearGiftbag.NewYearGiftbagMgr").getInstance():showPopupView() end
 jumpTable["5"] = function () 
    --迎财神

    local open =  ActivityController.getInstance():isOpenWelfareByKey("57695",'worship_god_of_wealth')

    if not open then 
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("168108"))
        return 
    end 
    local WorshipGodOfWealth = Drequire("game.sacrifice.WorshipGodOfWealth")
    local view = WorshipGodOfWealth:create()
    if view then
        PopupViewController:addPopupInView(view)
    end
end




function RamadanThemeCtl.getInstance()
    if not _RamadanThemeCtlInstance then
        _RamadanThemeCtlInstance = RamadanThemeCtl.new()
    end
    return _RamadanThemeCtlInstance
end
function RamadanThemeCtl:ctor()
    self.m_ThemeId  = "57698"
end


-- name  -- 活动名称
-- icon  -- 展示图片名称
-- clickIcon --点击时的外延图片/spine名称/动画名 
-- startTime --开始时间 2022-10-20-00-00
-- endTime  --结束时间 2022-10-20-00-00
-- des -- 2023年1月12日00:00 ~ 1月21日12:00 这个描述
-- nodeId --地图中的位置


function RamadanThemeCtl:getMainConfig()  --获得主题活动表哥
    if self.mainConfig then
        return self.mainConfig
    end
    self.mainConfig = {}
   

    local _xmlData = CCCommonUtilsForLua:getGroupByKey("spring_festival_theme")
    
    if _xmlData then 
        self.mainConfig = _xmlData
    end 
    --页表
    -- local _xmlData = CCCommonUtilsForLua:getGroupByKey("activity_theme_main")
    -- for k,v in pairs(_xmlData or {}) do
    --     if v.show == "1" then
    --         --local page = tonumber(v.page)
    --         --self.mainConfig[page] = v
    --         self.mainConfig[v.id] = v
    --     end
    -- end

    -- for index = 1,5  do 

    --     local nodeData = {}
    --     nodeData.name = "SpringFestival"..index 
    --     nodeData.icon = "SFT_btn_"..index
    --     nodeData.clickIcon = "SFT_btn_click_"..index
    --     nodeData.startTime = "2022-10-20-00-00"
    --     nodeData.endTime = "2022-12-20-00-00"
    --     nodeData.des = "SpringFestivalTheme_"..index.."2023年1月26日00:00 ~ 2月1日23:59；持续7天"
    --     nodeData.nodeId = tostring(index)
    --         -- body
    --     self.mainConfig[nodeData.nodeId] = nodeData
    -- end 
    return self.mainConfig 
end

function RamadanThemeCtl:setJumpActity(nodeId)
   

    if  jumpTable[nodeId] then 
        jumpTable[nodeId]()
    end 
end 
function RamadanThemeCtl:checkIcon()

   local mainCityLv = FunBuildController:call("getMainCityLv")
   
   if mainCityLv < 10  then
    -- body
      return 
   end
   if self:isOpen()  then
      
          self:tryCreateIcon()
    end
end
function RamadanThemeCtl:isOpen( ... )
    if isCrossServerNow() then return end
    local open =  ActivityController.getInstance():isOpenWelfareByKey(self.m_ThemeId,'Spring_Festival_Theme')
     
    if  not  open  then return false end

    return true
end



function RamadanThemeCtl:getIconConfig()
   return { iconName = "game.SpringFestivalTheme.SpringFestivalThemeIcon", iconType = 6, order = 2 }
end
function RamadanThemeCtl:tryCreateIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "create"})
end

function RamadanThemeCtl:tryDestroyIcon()
    UiCompoentControoller.getIconEvent():emit({icon_cfg = self:getIconConfig(), eventType = "destroy"})
end
----主UI ICON----
function RamadanThemeCtl:showPopView()   
    
    
    local configs = self:getMainConfig()
    if next(configs) == nil then 
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("52512583"))
        return 
    end 
    local view = Drequire("game.SpringFestivalTheme.SpringFestivalThemeMainView"):create()
    PopupViewController:addPopupInView(view)
end

function RamadanThemeCtl:getThemeName()
   local  name   = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel",self.m_ThemeId, "name") 
    
   return name or "52512545"
end 
--获得数据状态
function RamadanThemeCtl:getConfigState(config)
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




function RamadanThemeCtl:getTime(strDate)
	--时间格式 2022-01-17-00-00
	-- os.time(table)得到格林尼治时间为1970.01.01-00：00：00时本时区的时间(北京为8点)到本时区table时刻，经过的秒数
	local date = string.split(strDate,"-")
	local time = os.time({ year = tonumber(date[1]),  month =  tonumber(date[2]),  day = tonumber(date[3]), 
	hour =  tonumber(date[4] or 0), min =  tonumber(date[5] or 0), sec =  tonumber(date[6] or 0) })
	local zone = os.difftime(os.time(), os.time(os.date("!*t", os.time())))--时差
	return time + zone
end

function RamadanThemeCtl:requestThemenReward() -- 避免发多个的总请求
    -- body

    utils.requestServer( 'spring_festival.sign', 
    {}, nil, function ( tbl )
        createTableFlyReward(tbl.rewardArr)
        self:requestThemenData()
      --  gNotifierCenter:trigger(Events.ThemeGuideOnPower)
    end ,nil)
end


function RamadanThemeCtl:requestThemenData() -- 避免发多个的总请求
    -- body

    utils.requestServer('spring_festival.data', 
    {}, nil, function ( tbl )
       -- tbl.activityEndTime
       self.activityEndTime = tbl.activityEndTime
       self.hasSign = tbl.hasSign
       gNotifierCenter:trigger("msg_updateRedEnvelopes",tbl)
       
       --tbl.hasSign
    end ,nil)
end

return RamadanThemeCtl
