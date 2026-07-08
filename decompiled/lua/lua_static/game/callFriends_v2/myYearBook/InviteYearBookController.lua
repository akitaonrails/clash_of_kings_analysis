--@Description: 我的年鉴，仅回归用户可见
--@Author: HanXiaoQiang
--@Date: 2020-04-21 14:41:13
--@LastEditTime: 2020-05-08 15:26:56
local superClass = require("game.callFriends_v2.CallFriendsTemplateController")
local InviteYearBookController = class("InviteYearBookController",superClass)
local _instance = nil

--key与para2字段下的type对应，value是方法名
local YEAR_BOOK_TYPE = {
    register = "getRegisterTime", --注册时间
    maxPower = "getMaxPower",--最高战力
    achievement = "getAchievement",--成就数量
    mainCity = "getMainCity",--主堡等级
    winTimes = "getWinTimes",--攻城成功次数
    defenceTimes = "getDefenceTimes",--守成成功次数
    taskNum = "getTaskNum",--完成主线任务数量
    killNum = "getKillNum",--杀敌数量
}   

INVITE_YEAR_BOOK_NOTIFI = {
    UPDATE_VIEW = "msg.inviteFriends.yearbook.update", --年鉴界面刷新
}

INVITE_YEAR_BOOK_COMMAND = {
    BASE_DATA = "callofcok.yearsbook", --请求界面协议
}

function InviteYearBookController:getInstance()
    if _instance == nil then
        _instance = InviteYearBookController.new()
    end
    return _instance
end

function InviteYearBookController:ctor( )
    self.super:ctor()
    CC_SYNTHESIZE(self,"_registerTime","RegisterTime","")                    --注册时间
    CC_SYNTHESIZE(self,"_maxPower","MaxPower",0)                            --是否已结束
    CC_SYNTHESIZE(self,"_taskNum","TaskNum",0)                              --任务完成数量
    CC_SYNTHESIZE(self,"_killNum","KillNum","0")                              --杀敌数
    CC_SYNTHESIZE(self,"_winTimes","WinTimes",0)                            --攻城成功次数
    CC_SYNTHESIZE(self,"_defenceTimes","DefenceTimes",0)                    --防守成功次数
    CC_SYNTHESIZE(self,"_achievement","Achievement",0)                      --完成成就数量
    CC_SYNTHESIZE(self,"_mainCity","MainCity","0")                            --城堡等级
    self._showData = {} --要显示的列表数据
    self._isReturn = fasle
end

function InviteYearBookController:purge( )
    self.super:purge()
    _instance = nil
end

--任务界面
function InviteYearBookController:createView( viewSize )
    local view = Drequire("game.callFriends_v2.myYearBook.InviteYearBookView"):create(viewSize)
    if view then
        return view
    end
end

--开关判断
function InviteYearBookController:checkOpen( )
    return self._isOpen and self._isReturn
end

--年鉴只有回归玩家可见
function InviteYearBookController:setIsReturn(isReturn)
    self._isReturn = isReturn
end

--该界面数据基本不会变动，请求一次即可
function InviteYearBookController:reqData( )
    if not self.hasReqData then
        utils.requestServer(INVITE_YEAR_BOOK_COMMAND.BASE_DATA, {}, nil, function(data)
            self:parseServerData(data)
            CCSafeNotificationCenter:postNotification(INVITE_YEAR_BOOK_NOTIFI.UPDATE_VIEW)      
        end)
    else
        CCSafeNotificationCenter:postNotification(INVITE_YEAR_BOOK_NOTIFI.UPDATE_VIEW)
    end
end

--解析服务器数据
function InviteYearBookController:parseServerData(data)
    if data.achievement then
        self:setAchievement(atoi(data.achievement))
    end
    if data.maxPower then
        self:setMaxPower(CC_CMDITOA(atoi(data.maxPower)))
    end    
    if data.register then
        local date = CCCommonUtilsForLua:call("timeStampToYMD", atoi(data.register)/1000)        
        self:setRegisterTime(date)
    end
    if data.winTimes then
        self:setWinTimes(atoi(data.winTimes))
    end
    if data.defenceTimes then
        self:setDefenceTimes(atoi(data.defenceTimes))
    end
    if data.taskNum then
        self:setTaskNum(atoi(data.taskNum))
    end
    if data.killNum then
        self:setKillNum(CC_CMDITOA(atoi(data.killNum)))
    end
    local v_mainCityLv = FunBuildController:call("getMainCityLv") + FunBuildController:call("getMainCityHonorLv")
    if v_mainCityLv > 30 then
        self:setMainCity(getLang("160001")..(v_mainCityLv-30))
    else
        self:setMainCity(getLang("175774",v_mainCityLv))
    end
end

--获取显示数据
function InviteYearBookController:getShowData( )
    if not next(self._showData) then
        self._showData = {}
        --para1="invite_yearbook_01;title1;dialog_1|invite_yearbook_02;title2;dialog_2..." 
        --para2="type;order|type;order..."
        if  string.isNilOrEmpty(self:getPara1()) or string.isNilOrEmpty(self:getPara2()) then
            dump(self:getObjId(),"XML Error!!! check xml group is new_lucky_return and id is: ")
            return self._showData
        end
        local para1Tbl = string.splitNSep(self:getPara1(),"|;")
        local para2Tbl = string.splitNSep(self:getPara2(),"|;")
        if #para1Tbl ~= #para2Tbl then
            dump(self:getObjId(),"XML Error!!! check xml group is new_lucky_return and id is: ")
            return self._showData
        end
        local playerName = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("name")
        for i=1, #para1Tbl do
            local _type = para2Tbl[i][1]
            local value = 0
            if YEAR_BOOK_TYPE[_type] and self[YEAR_BOOK_TYPE[_type]] then
                value = self[YEAR_BOOK_TYPE[_type]](self)
            end
            local order = atoi(para2Tbl[i][2])
            local icon = para1Tbl[i][1]
            local title = getLang(para1Tbl[i][2])
            local dialog = getLang(para1Tbl[i][3],value)
            if _type == "register" then
                dialog = getLang(para1Tbl[i][3],playerName,value)
            end
            table.insert(self._showData,{
                icon=icon ,title=title ,dialog=dialog ,order=order
            })
        end
        table.sort( self._showData, function(a,b)
            return a.order < b.order
        end)
    end
    return self._showData
end

return InviteYearBookController