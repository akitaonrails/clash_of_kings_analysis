CivilizationDonateView = class("CivilizationDonateView", function() return PopupBaseView:call("create") end)
CivilizationDonateView.__index = CivilizationDonateView

---------------------------信息 Start ---------------------------
PrestigeDonateCmd = class("PrestigeDonateCmd", LuaCommandBase)
function PrestigeDonateCmd.create(count, itemUUid)
    local ret = PrestigeDonateCmd.new()
    ret:initWithName("civilization.prestige.donate")
	ret:putParam("itemUUid", CCString:create(tostring(itemUUid)))
	ret:putParam("num", CCInteger:create(tonumber(count)))
    return ret
end

function PrestigeDonateCmd:handleReceive(tbl)
    local flag, params = self:parseMsg(tbl)
    Dprint("BalanceInputCmd:handleReceive | parse flag=", flag)
    if (type(flag) == "boolean") then
        return flag
    end
    CCSafeNotificationCenter:postNotification("Civilization_Donate_Refresh",params)
    return true
end
--------------------------- 信息 End ---------------------------

function CivilizationDonateView:create()
    local ret = CivilizationDonateView.new()
    Drequire("game.civilization.prestige.CivilizationDonateView_ui"):create(ret, 1)
    if ret:initView() == false then
        return nil
    end
    return ret
end

function CivilizationDonateView:initView()
    self:registerTouchFuncs()
	local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
	self.ui.m_titleTxt:setString(getLang("190369"))
    self.m_xmlDataDonate = CCCommonUtilsForLua:getGroupByKey("reputation_donate")
    if self.m_xmlDataDonate == nil then
        MyPrint("CivilizationDetailView xmlData error! ")
        return false
    end

------------此处添加开关控制声望捐献界面是否显示新功能-------------------------------------
    
    if CCCommonUtilsForLua:isFunOpenByKey("reputation_donate_adder_open") == true then

        self.ui.m_pNodeNewFunction:setVisible(true)

        local newSize = self.ui.m_pNodeNewFunction:getContentSize()

        self.ui.m_listTableView:setPosition(cc.p(0,newSize.height))
        local getViewSize = self.ui.m_listTableView:getViewSize()
        self.ui.m_listTableView:setViewSize(cc.size(getViewSize.width,getViewSize.height - newSize.height))

        local bgSize = self.ui.m_pSprite_bg:getContentSize()

        local scale_x = newSize.width / bgSize.width

        local scale_y = newSize.height / bgSize.height

        self.ui.m_pSprite_bg:setScaleY(scale_y)
        self.ui.m_pSprite_bg:setScaleX(scale_x)

        local reputationXmlData = CivilizationController:getReputationDanateOnXMLData()
        
        local p_level = CivilizationController:showPlayerDonateLevel()   --获取玩家声望捐献等级

        self.ui.m_pLabe_level:setString(tostring(p_level))

        local donate_addition = CivilizationController:getPlayerNowAddition() 

        local num_addition = donate_addition + 100

        self.ui.m_pLabe_add:setString(tostring(num_addition).."%")

        self.ui.m_label_w1:setString(getLang("175790"))

        self.ui.m_label_w2:setString(getLang("175791"))

        self.ui.m_label_w3:setString(getLang("175792"))

        local next_lv_add = CivilizationController:getPlayerNextAddition() --获取玩家下一级的捐献加成

        self.ui.m_pLabel_next_add:setString(tostring(next_lv_add).."%")

        if next_lv_add == nil or next_lv_add == 0 then  --已达最大级
            self.ui.m_pLabel_next_add:setString(tostring(0).."%")
        else
            self.ui.m_pLabel_next_add:setString(tostring(next_lv_add).."%")
        end

        local p_level_exp = CivilizationController:showPlayerDonateExp() --获取玩家显示的经验值

        self.ui.m_pLabe_level:setPositionX(self.ui.m_label_w1:getContentSize().width/2 + self.ui.m_label_w1:getPositionX()+20)
        self.ui.m_pLabel_next_add:setPositionX(self.ui.m_label_w3:getContentSize().width/2 + self.ui.m_label_w3:getPositionX()+20)
        local next_level_exp = CivilizationController:getNextLevelNeedExp() --升级所需的经验值

         --根据等级计算当前捐献加成，整数不是百分比

        local donateMaxLv = CivilizationController:getPlayerDonateMaxLv()
                
        local next_level_addition = CivilizationController:getPlayerNextAddition()

        if next_level_exp <= 0 then --满级的情况下，p_level_exp
            next_level_exp = 1
            p_level_exp = 0
        end
        local percent = p_level_exp / next_level_exp   --进度条的设置                    
        if percent >= 1 then
            percent = 1
        else
            self.ui.m_pProgress_exp:setVisible(true)
            self.ui.m_pProgress_exp:setScaleX(percent)
        end

        if p_level >= donateMaxLv then
            self.ui.m_pLabel_show_exp:setString(getLang("175793"))
            self.ui.m_pLabel_show_exp:setColor(cc.c3b(196, 137, 61))
            self.ui.m_pLabel_next_add:setVisible(false)
            self.ui.m_label_w3:setVisible(false)
        else
            self.ui.m_pLabel_show_exp:setString(tostring(p_level_exp).."/"..tostring(next_level_exp))
        end
    else      
            self.ui.m_pNodeNewFunction:setVisible(false)
    end
---------------------------------------end-------------------------------------------
    --cell
    local xmlDataTbl = self:getDonateList()
    self.ui:setTableViewDataSource("m_listTableView", xmlDataTbl)
    if CivilizationController:getIsTopLevel(CivilizationController:getCivilizationPrestige()) then
        self.ui.m_contentTxt:setString(getLang("5530260"))
    else
        self.ui.m_contentTxt:setString(getLang("5530046", tostring(CC_CMDITOA(CivilizationController:getNowDonate())), tostring(CC_CMDITOA(CivilizationController:getDonateLimit()))))
    end
    local curCivType = CivilizationController:getCivilizationType()
    local curPrestige = CivilizationController:getCivilizationPrestige()
    local behaviorData = CivilizationController:getCivilizationBehaviorLimit()
    if curCivType ~= 0 then
        local level = CivilizationController:getReputaTionLevelByPoint(curPrestige)
        -- 声望等级数据
        local level = CivilizationController:getReputaTionLevelByPoint(curPrestige)
        local data = CivilizationController:getReputationLevelDatabyPoint(curPrestige)
        if data then
            MyPrint("data.action_limit",data.action_limit)
            self.ui.m_numLimitLabel:setString(getLang("5530227", (CC_CMDITOA(behaviorData[curCivType]) or "0"), tostring(CC_CMDITOA(data.action_limit * (1 + CCCommonUtilsForLua:call("getEffectValueByNum",2276)/100) + CCCommonUtilsForLua:call("getEffectValueByNum",2275)) or 0)))
            --2275：行为声望上限值增加
            --2276：行为声望上限值加成
        end
    end
    return true;
end

function CivilizationDonateView:onTouchBegan(x, y)
    return true
end

function CivilizationDonateView:onTouchMoved(x, y)
    -- body
end
function CivilizationDonateView:onTouchEnded(x, y)
    --body
end

function CivilizationDonateView:onEnter()
    UIComponent:call("showPopupView", 1)
    registerScriptObserver(self, self.getDonateBack, "Civilization_Donate_Refresh")
    registerScriptObserver(self, self.sendDonateMessage, "civilization_donate_message")
    registerScriptObserver(self, self.getDataBack, MSG_TOOL_CHANGE) 
end

function CivilizationDonateView:onExit()
    unregisterScriptObserver(self, "Civilization_Donate_Refresh")
    unregisterScriptObserver(self, "civilization_donate_message")
    unregisterScriptObserver(self, MSG_TOOL_CHANGE)
end

function CivilizationDonateView:sendDonateMessage( params )
	local tbl = dictToLuaTable(params)
    if tbl == nil then
        return
    end
	if tbl.count and tbl.itemUUid then
	    local cmd = PrestigeDonateCmd.create(tbl.count, tbl.itemUUid)
	    cmd:send()
	end
end

function CivilizationDonateView:getDonateBack( ref )
	 --limit上限
    local tbl = dictToLuaTable(ref)
    if tbl == nil or not tbl.prestigeValueLimit then
        return
    end
    CivilizationController:setNowDonate(tonumber(tbl.prestigeValueLimit))
    --cell
    local xmlDataTbl = self:getDonateList()
    self.ui:setTableViewDataSource("m_listTableView", xmlDataTbl)

    if CivilizationController:getIsTopLevel(CivilizationController:getCivilizationPrestige()) then
        self.ui.m_contentTxt:setString(getLang("5530260"))
    else
        self.ui.m_contentTxt:setString(getLang("5530046", tostring(CC_CMDITOA(CivilizationController:getNowDonate())), tostring(CC_CMDITOA(CivilizationController:getDonateLimit()))))       
    end

    if CCCommonUtilsForLua:isFunOpenByKey("reputation_donate_adder_open") == true then
        --更新玩家捐献等级和当前经验
        if not tbl.prestigeLev or not tbl.prestigeExp then
            return
        end

        CivilizationController:setPlayerDonateLevel(tonumber(tbl.prestigeLev))
        CivilizationController:setPlayerDonateExp(tonumber(tbl.prestigeExp))

        local level = CivilizationController:showPlayerDonateLevel()
            
        local next_level_exp = CivilizationController:getNextLevelNeedExp() 

        local donate_addition = CivilizationController:getPlayerNowAddition() 
        
        local next_level_addition = CivilizationController:getPlayerNextAddition()

        local p_level_exp = CivilizationController:showPlayerDonateExp() 

        self.ui.m_pLabe_level:setString(tostring(level))

        self.ui.m_pLabe_add:setString(tostring(donate_addition+100).."%")

        self.ui.m_pLabel_next_add:setString(tostring(next_level_addition).."%")   

        local donateMaxLv = CivilizationController:getPlayerDonateMaxLv()

        if next_level_exp <= 0 then
            next_level_exp = 1
            p_level_exp = 0
        end

        local percent = p_level_exp / next_level_exp

        if percent >= 1 then
            percent = 1
        else
            self.ui.m_pProgress_exp:setVisible(true)

            self.ui.m_pProgress_exp:setScaleX(percent)
        end

        if level >= donateMaxLv then
            self.ui.m_pLabel_show_exp:setString(getLang("175793"))
            self.ui.m_pLabel_show_exp:setColor(cc.c3b(196, 137, 61))
            self.ui.m_pLabel_next_add:setVisible(false)
            self.ui.m_label_w3:setVisible(false)
        else
            self.ui.m_pLabel_show_exp:setString(tostring(p_level_exp).."/"..tostring(next_level_exp))
        end
        self.ui.m_listTableView:reloadData()
    else      
            self.ui.m_pNodeNewFunction:setVisible(false)

    end

    local curCivType = CivilizationController:getCivilizationType()
    local curPrestige = CivilizationController:getCivilizationPrestige()
    local behaviorData = CivilizationController:getCivilizationBehaviorLimit()
    if curCivType ~= 0 then
        local level = CivilizationController:getReputaTionLevelByPoint(curPrestige)
        -- 声望等级数据
        local level = CivilizationController:getReputaTionLevelByPoint(curPrestige)
        local data = CivilizationController:getReputationLevelDatabyPoint(curPrestige)
        if data then
            MyPrint("data.action_limit", data.action_limit)
            self.ui.m_numLimitLabel:setString(getLang("5530227", (CC_CMDITOA(behaviorData[curCivType]) or "0"),  tostring(CC_CMDITOA(data.action_limit * (1 + CCCommonUtilsForLua:call("getEffectValueByNum",2276)/100) + CCCommonUtilsForLua:call("getEffectValueByNum",2275)) or 0)))
            --2275：行为声望上限值增加
            --2276：行为声望上限值加成
        end
    end
end
function CivilizationDonateView:getDataBack( ref )
    --limit上限
    --local tbl = dictToLuaTable(ref)
    --if tbl == nil then
        --return
    --end
	--cell
    local xmlDataTbl = self:getDonateList()
    self.ui:setTableViewDataSource("m_listTableView", xmlDataTbl)
end

function CivilizationDonateView:getDonateList()
    if self.m_xmlDataDonate == nil then
        self.m_xmlDataDonate = CCCommonUtilsForLua:getGroupByKey("reputation_donate")
        if self.m_xmlDataDonate == nil then
            MyPrint("CivilizationDetailView xmlData error! ")
            return false
        end
    end
    --cell
    local xmlDataTbl = {}
    for k,v in pairs(self.m_xmlDataDonate) do
        if v.default_show == "0" then
            local tinfo = ToolController:call("getToolInfoForLua", tonumber(v.itemid))
            if tinfo and tinfo:call("getCNT") > 0 then
                table.insert(xmlDataTbl , v)
            end
        else
            table.insert(xmlDataTbl , v)
        end
    end
    table.sort(xmlDataTbl, function(a, b) return a.id < b.id end)
    return xmlDataTbl
end

function CivilizationDonateView:onHelpButtonClick()
    LuaController:call("showFAQ","45269")
end

return CivilizationDonateView