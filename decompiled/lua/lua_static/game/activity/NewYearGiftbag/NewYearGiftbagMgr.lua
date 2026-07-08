local NewYearGiftbagMgr = class("NewServerChargeMgr")

local s_instance = s_instance or nil

function NewYearGiftbagMgr.getInstance()
    if not s_instance then
        s_instance = NewYearGiftbagMgr.new()
        guiCommonGlobal.controllerAutoPurge(s_instance)
    end
    return s_instance
end

function NewYearGiftbagMgr:ctor()
    self.plannerbless_data = "plannerbless_data"
    self.plannerbless_step = "plannerbless_step"
end

function NewYearGiftbagMgr:firstPopupView()
    
     
    if not self:isOpen() then
        -- body
        return 
    end
    --当天首次登录
    local date = os.date("!%Y-%m-%d",getWorldTime())
    if cc.UserDefault:getInstance():getStringForKey("NewYearGiftbag","") ~= tostring(date) then
        --当天首次登录
        cc.UserDefault:getInstance():setStringForKey("NewYearGiftbag",tostring(date))
        -- print("cjh---------yesdate")
        self:showPopupView()
    else
        -- print("cjh---------nodate")
    end
end


function NewYearGiftbagMgr:isOpen()
  
    local open =  ActivityController.getInstance():isOpenWelfareByKey("57697",'planner_bless')
     
    if  not  open  then return false end

    return true
end 
function NewYearGiftbagMgr:showPopupView()

    if not self:isOpen() then 
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("168108"))
        return 
    end 
    CCLoadSprite:call("loadDynamicResourceByName", "NewYearMain_face")
    if self:getPresentData() then
        self:reqPresentData()
    end
end

---------------------Strat  plannerbless.data  策划祝福 返回数据详情   
function NewYearGiftbagMgr:reqPresentData()  
	local cmd = 'plannerbless.data'
	local params = nil
	utils.requestServer( cmd, params, nil, function ( tbl )
		self:parsePresentData(tbl)
	end )
    -- self:parsePresentData({curDay=1})
end

function NewYearGiftbagMgr:parsePresentData(tbl)
    if tbl then
        local panel_data = CCCommonUtilsForLua:getPropDictByIdGroup("activity_panel", "57697")
        -- self.para2 ="360301:360302;36005606,360303:360304;36007998|360311:360312;36005606,360313:360314;36007998|360321:360322;36005606,360323:360324;36007998|360331:360332;36005606,360333:360334;36007998|360341:360342;36005606,360343:360344;36007998"

        self.para4 = panel_data.para4
        self.group_para2_buttons = {}
        self.group_para2 = {}
        self.curDay = tbl.curDay
        local group2 = string.split(panel_data.para2, "|")
        local days2 = string.split(group2[tonumber(tbl.curDay)], ",")
        for k,v in pairs(days2) do
            local data = string.split(v, ":")
            table.insert(self.group_para2_buttons,data[1])
            self.group_para2[data[1]] = {}
            for i,j in pairs(string.split(data[2], ";")) do
                table.insert(self.group_para2[data[1]], j)
            end
        end

        self.group_para3 = {}
        -- self.para3 = "169709,380300|169709,380300|169709,380300|169709,380300|169709,380300"
        local group3 = string.split(panel_data.para3, "|")
        local days3 = string.split(group3[tonumber(tbl.curDay)], ",")
        for k,v in pairs(days3) do
            table.insert(self.group_para3, v)
        end

        self.dataDayStep = {step = 0}
        if tbl.dataDay then
            for k,v in pairs(tbl.dataDay) do
                if v.value == "-1" then
                    break
                end
                self.dataDayStep = {step = tonumber(v.step),value = v.value}
            end
        end
        loadCommonResource(2, true)

        if self.dataDayStep.step == 0 then
            local view = Drequire("game.activity.NewYearGiftbag.NewYearGiftbagOne").create()
            PopupViewController:addPopupView(view)
        elseif self.dataDayStep.step == 1 then
            local NewYearGiftbagTwo = Drequire("game.activity.NewYearGiftbag.NewYearGiftbagTwo")
            local view = NewYearGiftbagTwo:create(self.dataDayStep.value)
            PopupViewController:addPopupView(view)
        elseif self.dataDayStep.step == 2 then
            gNotifierCenter:trigger("msg_ThemeSky_checkGodGuide")
            -- local NewYearGiftbagThree = Drequire("game.activity.NewYearGiftbag.NewYearGiftbagThree")
            -- local view = NewYearGiftbagThree:create()
            -- PopupViewController:addPopupView(view)
        end

        dump(tbl, "plannerbless.data")
	    -- gNotifierCenter:trigger(self.plannerbless_data)
    end
end

function NewYearGiftbagMgr:getPresentData()
	return self.m_presentData or {}
end

---------------------Strat  plannerbless.step  策划祝福 步数
function NewYearGiftbagMgr:reqPresentStep(step,value)
	local cmd = 'plannerbless.step'
	local params = nil
    if value then
        params = {{"step",CCInteger:create(step)},{"value",CCString:create(value)}}
    else
        params = {{"step",CCInteger:create(step)}}
    end
	utils.requestServer( cmd, params, nil, function ( tbl )
		self:parsePresentStep(tbl)
	end )
    -- self:parsePresentStep({})
end

function NewYearGiftbagMgr:parsePresentStep(tbl)
    if tbl then
        dump(tbl, "plannerbless.step")
        if tbl.rewardArray then
	        gNotifierCenter:trigger(self.plannerbless_step,tbl.rewardArray)
            gNotifierCenter:trigger("msg_SpringFestival2023_dataRefresh")
        else
            gNotifierCenter:trigger(self.plannerbless_step)
        end
    end
end

function NewYearGiftbagMgr:getPresentStep()
	return self.m_presentStep or {}
end

function NewYearGiftbagMgr:checkUseNewCfg()
    local ret = CCCommonUtilsForLua:call("getPropByIdGroup","activity_panel", "57697", "para6")
    ret = ret == "" and "" or ret
    return ret
end

function NewYearGiftbagMgr:getCurDay()
    return self.curDay
end

function NewYearGiftbagMgr:getCurDayTalker()
    local data = CCCommonUtilsForLua:getPropDictByIdGroup("activity_panel", "57697")
    --data.para7 = "Talk_1;Talk_2;Talk_3;Talk_4;Talk_4"
    if data and data.para6 and not string.isNilOrEmpty(data.para6) then
        local talkers = string.split(data.para6, ";")
        local curDay = tonumber(self:getCurDay())
        if #talkers > 0 and talkers[curDay] then
            if #talkers == 1 then
                return talkers[1]
            else
                return talkers[curDay]
            end
        end
    end
    return "Talk_1"
end

return NewYearGiftbagMgr