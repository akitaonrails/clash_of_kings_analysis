--黑骑士 数据处理
local HeiqishiCtl = class("HeiqishiCtl")

local _HeiqishiCtlInstance = nil

function HeiqishiCtl.getInstance()
    if not _HeiqishiCtlInstance then
        _HeiqishiCtlInstance = HeiqishiCtl.new()
    end
    return _HeiqishiCtlInstance
end

function HeiqishiCtl:ctor()
    self.m_id = "57002"
end

function HeiqishiCtl:getActId(  )
	return self.m_id
end

--主界面数据
function HeiqishiCtl:reqData()
    utils.requestServer( 'monster.siege.activity.info', 
        {}, nil, function ( tbl ,params)
            self.aActivityInfo = tbl
            -- local info = ActivityController.getInstance():getProperty("aActivityInfo")
            -- info:call("parse",params)
            gNotifierCenter:trigger("MSG_HEIQISHI_INFO")
    end ,nil)
end
--个人积分排行榜
function HeiqishiCtl:reqUserRankData()
    utils.requestServer( 'ms.get.user.top.info', 
        {}, nil, function ( tbl ,params)
            self.useRankData = tbl
            
            gNotifierCenter:trigger("MSG_HEIQISHI_RANK_INFO")
    end ,nil)
end
--联盟积分排行榜
function HeiqishiCtl:reqAllianceRankData()
    utils.requestServer( 'ms.get.top.info', 
        {}, nil, function ( tbl ,params)
            self.allianceRankData = tbl
            
            gNotifierCenter:trigger("MSG_HEIQISHI_RANK_INFO")
    end ,nil)
end
function HeiqishiCtl:reqStart(difficult)
    utils.requestServer( 'monster.siege.start', 
    {{"difficulty",CCInteger:create(difficult)}}, nil, function ( tbl )
        
        if tbl.pointId then
            CCCommonUtilsForLua.jumpToTarget(11,tbl.pointId)
        end
       
    end ,nil)
end

function HeiqishiCtl:getConfigsByGroup(group)
    if not group then 
        return  
    end
    if not self.rewardConfig then
        self.rewardConfig = {}
       local xmlData = luaXmlController:getGroupByKey("monster_siege_reward")
       for k,v in pairs(xmlData) do
           if  not self.rewardConfig[v.group] then
               self.rewardConfig[v.group] = {}
           end
           if  not self.rewardConfig[v.group][v.difficult] then
               self.rewardConfig[v.group][v.difficult] = {}
           end
           self.rewardConfig[v.group][v.difficult][tonumber(v.index)] = v
         
       end
    end
   
    return self.rewardConfig[group]
   
end
function HeiqishiCtl:getConfigsByGroupDifficult(group,difficult)
    difficult = tostring(difficult)
    local groups = self:getConfigsByGroup(group)
    return groups[difficult]
end
function HeiqishiCtl:HeiqishiAllianceAction(dict)
    local action = dict:objectForKey("action"):getCString()
    if action == "open_HeiqishiView" then
        --跳转联盟黑骑士活动57002
        require("game.activity.Heiqishi.HeiqishiCtl").getInstance():showPopView()
       
    elseif action == "getIsOpen" then
        local isOpen = self:isOpen() and "1" or "0"
        if isOpen then
            CCLoadSprite:call("loadDynamicResourceByName", "Heiqishi_face")
        end
       
        dict:setObject(CCString:create(isOpen),"isOpen")
    elseif action == "getCellData" then
        local name = "52666506"
        local icon = "allianceHeiqishi"
        dict:setObject(CCString:create(name),"cellName")
        dict:setObject(CCString:create(icon),"cellName")
    end
end

function HeiqishiCtl:showPopView()
    local xmlData = luaXmlController:getGroupByKey("monster_siege_reward")
    if table.isNilOrEmpty(xmlData) then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("684123"))
        return
    end
    --没有联盟的情况下跳转加入联盟界面
    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	if not playerInfo:call("isInAlliance") then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("111138"))
		PopupViewController:call("removeAllPopupView")
    	LuaController:call("openJoinAllianceView")
		return
    end
    CCLoadSprite:call("loadDynamicResourceByName", "Heiqishi_face")
    local view = Drequire("game.activity.Heiqishi.HeiqishiMainView"):create()
    PopupViewController:addPopupInView(view)
end
function HeiqishiCtl:isOpen( ... )
    if isFunOpenByKey("monster_siege_manager_new") == false then return end
   
    return  ActivityController.getInstance():isActivityOpenWithTime("57002")
end

function HeiqishiCtl:getDifficultStrByNum(num)
    local str = ""
    local difficultyStr = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.m_id, "difficultyStr")
    if not string.isNilOrEmpty(difficultyStr) then
        local temp = string.splitNSep(difficultyStr, "|;")
        for k,v in pairs(temp) do
            if v[1] == tostring(num) then
                str = getLang(v[3])
                return str
            end
        end
    end
    return str
end

function HeiqishiCtl:purge()
    _HeiqishiCtlInstance = nil
end

-- 必须实现的函数，按钮显示
function HeiqishiCtl:checkOpen()
    if not isFunOpenByKey("monster_siege_manager_new") then
        return false
    end

    if not isFunOpenByKey("monster_siege_manager_opt") then
        return false
    end

    if isCrossServerNow() then
        return false
    end

    local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	if not playerInfo:call("isInAlliance") then
        return false
    end

    local obj = ActivityController:call("getInstance"):call("getActObj", self.m_id)
    if not obj then
        return false
    end

    local startTime = obj:getProperty("startTime")
    local endTime = obj:getProperty("endTime")
    local now = getWorldTime()
    local preStamp = tonumber(CCCommonUtilsForLua:getPropByIdGroup("data_config", "monster_siege", "k1")) or 0
    if now + preStamp < startTime then -- 预告期
        return false
    end
    if now > endTime then
        return false
    end

    return true
end

-- 必须实现的函数，或者返回nil,或者0，则不显示提示数量
function HeiqishiCtl:getTipsCount()
    return self:getRedDotNum()
end

-- 必须实现的函数，创建对应页面
function HeiqishiCtl:createView(viewSize)
    CCLoadSprite:call("loadDynamicResourceByName", "Heiqishi_face")
    local view = Drequire("game.activity.Heiqishi.HeiqishiMainView2"):create(viewSize)
    return view
end

-- 必须实现的函数：名字
function HeiqishiCtl:getObjName()
    local objName = CCCommonUtilsForLua:call("getPropByIdGroup", "activity_panel", self.m_id, "name")
    local param = HeiqishiNewSkinController:call("getInstance"):call("getActName")
    local name = getLang(objName, param)
    return name
end

-- 必须实现的函数:图片
function HeiqishiCtl:getObjIcon()
    CCLoadSprite:call("loadDynamicResourceByName", "Heiqishi_face")
    local icon = "Ativity_iconLogo_3.png"
    local scale = 0.8
    local tpic, isdef = utils.getWelfareIntegrateIconSafeSprite(icon)
    if not isdef then
        tpic:setScale(scale)
    end
    return tpic
end

function HeiqishiCtl:getRedDotNum()
    if not self:checkOpen() then
        return 0
    end
    return 0
end

return HeiqishiCtl
