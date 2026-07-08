--[[
    一键切换：天赋 改版
    部分逻辑沿用QuickEquipmentDetailTalentView
]]

local QuickEquipmentController_v2020 = require("game.QuickEquipment_v2020.QuickEquipmentController_v2020")

local QuickEquipmentDetailTalentView_v2020 = class("QuickEquipmentDetailTalentView_v2020",
    function()
        return cc.Layer:create()
    end
)
QuickEquipmentDetailTalentView_v2020.__index = QuickEquipmentDetailTalentView_v2020

local NewHeroEquipPanel = Drequire("game.hero.NewUI.NewHeroEquipPanel")
local HeroTalentCell = Drequire("game.hero.NewUI_v2.HeroTalentCell")

local cellWidth = 80
local cellHeight = 244
local cellContentWidth = 164
local cellContentHeight = 233
local addCellNum = 0
local SKILL_TAB_BTN_COUNT = 5 -- 技能组标签页数量

function QuickEquipmentDetailTalentView_v2020:create(param)
	local view = QuickEquipmentDetailTalentView_v2020.new()
	if view:initView(param) == false then
		return nil
	end
  	return view
end

function QuickEquipmentDetailTalentView_v2020:initView(param)
    self.viewSize = param.viewSize
    self.heroInfo = param.heroInfo
    self.saveBtn = param.saveBtn

    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 7, true)

    for i = 1, 3 do
        self["onTabClick"..i] = function()
            self:onTabClick(i)
        end
    end

    -- 因按钮过多，故而在此处理函数
    local proxy = cc.CCBProxy:create()
    local ccbiURL = "QuickEquipmentDetailTalentView_v2.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        Dprint("QuickEquipmentDetailTalentView_v2020 loadccb Lua_GoldAdCommonCell error")
        return false
    end
    self:setContentSize(self.viewSize)

    -- 初始化解锁检测条件
    self:initCastleCondition()
    self:initVipCondition()
    self:initSvipCondition()
    self:initNewSkillChangeBtn()

    local layer = cc.LayerColor:create(cc.c4b(0, 0, 0, 255))
    layer:setContentSize(self.viewSize)
    self:addChild(layer)

    self:addChild(nodeccb)
    nodeccb:setPositionY(self.viewSize.height)

    self.m_parNode:setPositionY(0 - self.viewSize.height)

    self.talentGroupInfo = CCCommonUtilsForLua:getGroupByKey("general_ab")
    local skillData = CCCommonUtilsForLua:getGroupByKey("ab")

    for key, skill in pairs(skillData) do
        self.talentGroupInfo[key] = skill
    end

    self.hasChanged = false
    return true
end

function QuickEquipmentDetailTalentView_v2020:onShow()
    -- 配置中所选天赋页
    self.selectMapIdx = QuickEquipmentController_v2020.getInstance():getSettingSkillIndex()
    if self.selectMapIdx <= 0 then
        self.selectMapIdx = 1
        self.hasChanged = true
    end

    self.m_spr_clicked_arr[self.selectMapIdx]:setVisible(true)
    self:initTalent(true)
    self:initLogic(false)
    self.saveBtn:setEnabled(self.hasChanged)
end


function QuickEquipmentDetailTalentView_v2020:onTouchBegan(x, y)
    return true
end

function QuickEquipmentDetailTalentView_v2020:onTouchMoved(x, y)

end

function QuickEquipmentDetailTalentView_v2020:onTouchEnded(x, y)

end

-- 初始化城堡等级条件
function QuickEquipmentDetailTalentView_v2020:initCastleCondition() -- 城堡等级条件
    local castle_str = CCCommonUtilsForLua:getPropById("99006", "k4")
    self.m_castle_condition_arr = {}
    if castle_str then
        local castle_arr = string.split(castle_str, "|")
        for i, v in ipairs(castle_arr) do
            self.m_castle_condition_arr[i] = tonumber(v)
        end
    else
        -- 可以用于处理旧版条件
    end
end

--[[
    ---------------- checkCastleCondition 判断城堡等级条件 ----------------
    - 参数                  必须(*)/可选(?)   注释     
    - selIndex                  *           选择序号对应self.selectMapIdx， 0-4之间
    - needShowDialog            ?           是否弹出提示框
]]
function QuickEquipmentDetailTalentView_v2020:checkCastleCondition(selIndex, needShowDialog)
    if self.m_castle_condition_arr and #self.m_castle_condition_arr >= selIndex+1 then
        local checkLevel = self.m_castle_condition_arr[selIndex+1] 
        local mainCityLv = FunBuildController:call("getMainCityLv") + FunBuildController:call("getMainCityHonorLv")

        if checkLevel ~= nil and (mainCityLv >= checkLevel or checkLevel <= 0) then
            return true
        else
            if needShowDialog then
                YesNoDialog:call("show", _lang_1("101603", tostring(checkLevel)), nil) -- 101603=城堡等级达到{0}解锁该功能
                return false
            end
        end
    end
    return false
end


-- 初始化vip等级条件
function QuickEquipmentDetailTalentView_v2020:initVipCondition()
    local vip_str = CCCommonUtilsForLua:getPropById("99006", "k5")
    self.m_vip_condition_arr = {}
    if vip_str then
        local vip_arr = string.split(vip_str, "|")
        for i, v in ipairs(vip_arr) do
            self.m_vip_condition_arr[i] = tonumber(v)
        end
    else
        -- 可以用于处理旧版条件
    end
end

--[[
    ---------------- checkVipCondition 判断vip等级条件 ----------------
    - 参数                  必须(*)/可选(?)   注释     
    - selIndex                  *           选择序号对应self.selectMapIdx， 0-4之间
    - needShowDialog            ?           是否弹出提示框
]]
function QuickEquipmentDetailTalentView_v2020:checkVipCondition(selIndex, needShowDialog)
    if self.m_vip_condition_arr and #self.m_vip_condition_arr >= selIndex+1 then
        local checkLevel = self.m_vip_condition_arr[selIndex+1] 
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
        -- local SVIPLevel = playerInfo:getProperty("SVIPLevel")
        local vipPoints = playerInfo:getProperty("vipPoints")
        local vipLevel = VipUtil:call("getVipLevel", vipPoints)

        if checkLevel ~= nil and (vipLevel >= checkLevel or checkLevel <= 0) then
            return true
        else
            if needShowDialog then
                YesNoDialog:call("show", _lang_1("173107", tostring(checkLevel)), nil) --//173107=VIP等级达到{0}级后解锁
                return false
            end
        end
    end
    return false
end


-- 初始化svip等级条件
function QuickEquipmentDetailTalentView_v2020:initSvipCondition()
    local svip_str = CCCommonUtilsForLua:getPropById("99006", "k6")
    self.m_svip_condition_arr = {}
    if svip_str then
        local svip_arr = string.split(svip_str, "|")
        for i, v in ipairs(svip_arr) do
            self.m_svip_condition_arr[i] = tonumber(v)
        end
    else
        -- 可以用于处理旧版条件
    end
end

--[[
    ---------------- checkSvipCondition 判断svip等级条件 ----------------
    - 参数                  必须(*)/可选(?)   注释     
    - selIndex                  *           选择序号对应self.selectMapIdx， 0-4之间
    - needShowDialog            ?           是否弹出提示框
]]
function QuickEquipmentDetailTalentView_v2020:checkSvipCondition(selIndex, needShowDialog)
    if self.m_svip_condition_arr and #self.m_svip_condition_arr >= selIndex+1 then
        local checkLevel = self.m_svip_condition_arr[selIndex+1]
        local svipLevel = GlobalData:call("shared"):getProperty("playerInfo"):getProperty("SVIPLevel")

        if checkLevel ~= nil and (svipLevel >= checkLevel or checkLevel <= 0) then
            return true
        else
            if needShowDialog then
                YesNoDialog:call("show", _lang_1("137657", tostring(checkLevel)), nil) --//137657=尊敬的领主大人，您需要达到SVIP{0}才能使用该功能。
                return false
            end
        end
    end
    return false
end

-- 新版技能组按钮
function QuickEquipmentDetailTalentView_v2020:initNewSkillChangeBtn()
    self.m_btn_tab_arr = {}
    self.m_spr_lock_arr = {}
    self.m_spr_clicked_arr = {}
    self.m_title_arr = {}
    for i = 1, SKILL_TAB_BTN_COUNT do
        self.m_btn_tab_arr[i] = self["m_btn_tab_"..i]
        self.m_spr_lock_arr[i] = self["m_spr_lock_"..i]
        self.m_spr_clicked_arr[i] = self["m_spr_clicked_"..i]
        self.m_title_arr[i] = self["m_title_"..i]

        -- 判定是否达到解锁条件
        local checkIndex = i - 1
        local canUnlock = self:checkCastleCondition(checkIndex, false) and self:checkVipCondition(checkIndex, false) and self:checkSvipCondition(checkIndex, false)
        self.m_spr_lock_arr[i]:setVisible(not canUnlock)

        -- 技能组名
        self.m_title_arr[i]:setString(getLang("660911")..i) -- 660911 技能组
    end
end

-- 2019-10-28 统一处理技能组页签切换 btn_index 范围与self.selectMapIdx一致（0-4），分别对应技能组1-5
function QuickEquipmentDetailTalentView_v2020:onSkillChangeImpl(btn_index)
    -- 检测城堡、vip、svip条件
    if self:checkCastleCondition(btn_index-1, true) and self:checkVipCondition(btn_index-1, true) and self:checkSvipCondition(btn_index-1, true) then
        if self.selectMapIdx == btn_index then
            return
        end

        if self.selectMapIdx then
            self.m_spr_clicked_arr[self.selectMapIdx]:setVisible(false)
        end
        self.selectMapIdx = btn_index
        self.m_spr_clicked_arr[self.selectMapIdx]:setVisible(true)
        -- self:refreshView()

        self:initTalent(true)
        self:initLogic(true)
        self.hasChanged = self.selectMapIdx ~= QuickEquipmentController_v2020.getInstance():getSettingSkillIndex()
        self.saveBtn:setEnabled(self.hasChanged)
    end
end

function QuickEquipmentDetailTalentView_v2020:onSkillGroupChange1(pSender, pCCControlEvent)
    -- CCLOGFUNC()
    -- 检测城堡、vip、svip条件
    self:onSkillChangeImpl(1)
end

function QuickEquipmentDetailTalentView_v2020:onSkillGroupChange2(pSender, pCCControlEvent)
    -- CCLOGFUNC()
    local ds_switch = CCCommonUtilsForLua:getPropById("99006", "k3")
    if(CCCommonUtilsForLua:call("checkVersion", ds_switch)==false) then
        YesNoDialog:call("show", _lang("138145"), nil)--//138145=功能即将开放，敬请期待！
        return
    end

    -- 检测城堡、vip、svip条件
    self:onSkillChangeImpl(2)
end

-- 2019-10-28 hyp 新增技能组按钮
function QuickEquipmentDetailTalentView_v2020:onSkillGroupChange3(pSender, pCCControlEvent)
    -- CCLOGFUNC()
    local ds_switch = CCCommonUtilsForLua:getPropById("99006", "k3")
    if(CCCommonUtilsForLua:call("checkVersion", ds_switch)==false) then
        YesNoDialog:call("show", _lang("138145"), nil)--//138145=功能即将开放，敬请期待！
        return
    end

    -- 检测城堡、vip、svip条件
    self:onSkillChangeImpl(3)
end

function QuickEquipmentDetailTalentView_v2020:onSkillGroupChange4(pSender, pCCControlEvent)
    -- CCLOGFUNC()
    local ds_switch = CCCommonUtilsForLua:getPropById("99006", "k3")
    if(CCCommonUtilsForLua:call("checkVersion", ds_switch)==false) then
        YesNoDialog:call("show", _lang("138145"), nil)--//138145=功能即将开放，敬请期待！
        return
    end

    -- 检测城堡、vip、svip条件
    self:onSkillChangeImpl(4)
end

function QuickEquipmentDetailTalentView_v2020:onSkillGroupChange5(pSender, pCCControlEvent)
    -- CCLOGFUNC()
    local ds_switch = CCCommonUtilsForLua:getPropById("99006", "k3")
    if(CCCommonUtilsForLua:call("checkVersion", ds_switch)==false) then
        YesNoDialog:call("show", _lang("138145"), nil)--//138145=功能即将开放，敬请期待！
        return
    end

    -- 检测城堡、vip、svip条件
    self:onSkillChangeImpl(5)
end

function QuickEquipmentDetailTalentView_v2020:onTabClick(index)
    if self.tabNum == index then
        return
    end
    self.nowSkillId = ""
    self:onTabChanged(index)
end

function QuickEquipmentDetailTalentView_v2020:initLogic(isRefresh)    
    self.m_canUseTable = {}
    local offset = self.m_scrollView:getContentOffset()
    offset.y = math.max(self.m_scrollView:minContainerOffset().y, math.min(self.m_scrollView:maxContainerOffset().y, offset.y))
    self:updateTalenetNum()
    self:onTabChanged(self.tabNum or 1)   
    if isRefresh then
        self.m_scrollView:setContentOffset(offset)
    end
end

function QuickEquipmentDetailTalentView_v2020:initTalent(beRefresh)
    local _actorId = SettingListPlayerId
    local _talentGroupStr = "50000;50001;50002"
    
    if self.heroInfo.type == 1 then --英雄
        _actorId = self.heroInfo.hero.id
        _talentGroupStr = CCCommonUtilsForLua:getPropById(_actorId,"general_ab")--88203;88204;88205

        local talent = HeroManager.getHeroTalentInfo(_actorId)
        local leftNum = self.heroInfo.hero.talentPoint
        for _, talentLevel in pairs(talent) do
            leftNum = leftNum + tonumber(talentLevel)
        end
        self.maxTalentNum = leftNum
    else
        local playerInfo = GlobalData:call("shared"):getProperty("playerInfo")
        local key = playerInfo:getProperty("level") + 100100
        local num = tonumber(CCCommonUtilsForLua:getPropById(tostring(key),"endowment"))
        num = num + playerInfo:getProperty("skillPoint")
        self.maxTalentNum = num
    end

    self.m_heroId = _actorId

    self.talentGroup = {}           -- 存储技能组信息tbl
    local _talentGroup = string.split(_talentGroupStr, ";")       -- 技能组
    if _talentGroup then
        for i = 1, #_talentGroup do
            local _talentId = _talentGroup[i]
            if _talentId then
                self.talentGroup[i] = self.talentGroupInfo[_talentId]
                self["m_tabTxt"..i]:setString(getLang(self.talentGroup[i].name))
            end
        end
        if #_talentGroup==1 then
            for i = 1,3 do
                self['m_tab'..i]:getParent():setVisible(false)
            end
            local _offsetH = 130
            if self.initTipsNodeY == nil then
                self.initTipsNodeY = self.m_tipsNode:getPositionY()
                self.initDivLineY = self.m_divLine:getPositionY()
                self.initContainerY = self.m_container:getPositionY()
            end
            self.m_tipsNode:setPositionY(self.initTipsNodeY + _offsetH)
            self.m_divLine:setPositionY(self.initDivLineY + _offsetH)
            self.m_container:setPositionY(self.initContainerY + _offsetH)
        end

        if not self.m_scrollView then
            local listSize = cc.size(640, self.viewSize.height + self.m_container:getPositionY())
            self.m_container:setContentSize(listSize)
            self.m_aniContainer:setContentSize(listSize)

            self.mainNode = cc.Node:create()
            self.m_scrollView = cc.ScrollView:create()
            self.m_scrollView:addChild(self.mainNode)
            if self.m_scrollView ~= nil then
                self.m_scrollView:setViewSize(CCSize(self.m_container:getContentSize().width,self.m_container:getContentSize().height))
                self.m_scrollView:setPosition(cc.p(0,0))
                self.m_scrollView:ignoreAnchorPointForPosition(true)
                self.m_scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
                self.m_scrollView:setBounceable(true)
                self.m_container:addChild(self.m_scrollView)
            end
        end
    end

    -- local curMapIdx = QuickEquipmentController_v2020.getInstance():getSettingSkillIndex()
    self:initCurTalentList()
    local titleStr = getLang("105031")..":"..tostring(self.leftPoint)   --105031=技能点
    self.m_expTxt:setString(titleStr)

    self.tabNum = nil
end

function QuickEquipmentDetailTalentView_v2020:initCurTalentList()
    self.curTalentList = {}
    local general = GlobalData:call("shared"):getProperty("generals")
    local generalInfo = table.firstvalue(general)
    if generalInfo then
        -- 当前设置的天赋页
        local skillMap = generalInfo:getProperty("generalSkillMaps")

        for key, value in pairs(skillMap[self.selectMapIdx-1]) do
            if not  self.curTalentList[key] then
                self.curTalentList[key] = {}
            end

            for subKey, subVal in pairs(value) do
                if not self.curTalentList[key][subKey] then
                    self.curTalentList[key][subKey] = {}
                end

                self.curTalentList[key][subKey] = subVal:getProperty("level")
            end
        end
    end
end

function QuickEquipmentDetailTalentView_v2020:updateTalenetNum()
    local curNum = 0
    for i = 1, #self.talentGroup do
        local num = 0
        local id = self.talentGroup[i].id
        for skillId, level in pairs(self.curTalentList[id] or {}) do
            -- 622800、622900：天赋获得的技能，不计入技能点计算
            if skillId ~= "622800" and skillId ~= "622900" then
                local source = CCCommonUtilsForLua:call("getPropByIdGroup","sk",skillId,"source")
                if source == "1" then
                    num = num + level
                end
            end
        end
        self["m_tabValue"..i]:setString(tostring(num))
        curNum = curNum + num
    end
    self.leftPoint = self.maxTalentNum - curNum
    local titleStr = string.format("%s: %d", getLang("105031"), self.leftPoint)     --105031=技能点
    self.m_expTxt:setString(titleStr)
end

function QuickEquipmentDetailTalentView_v2020:getTalentListById(groupId)
    if self.curTalentList[groupId] == nil then
        self.curTalentList[groupId] = {}
    end

    return self.curTalentList[groupId]
end


function QuickEquipmentDetailTalentView_v2020:addRepeatBg(num)
    -- local singleRepeatSpr = CCLoadSprite:createSprite("UI_UseSkill_picture_blackwhite.png")
    local singleRepeatSpr = CCLoadSprite:createSprite("full_screen.png")
    local batchNode = CCSpriteBatchNode:createWithTexture(singleRepeatSpr:getTexture())
    self.node_repeatBg:addChild(batchNode)
    local convert = CCCommonUtilsForLua:call("covertHSBToRGB",20, 0.77, 1.0)
    if num == 1 then

    elseif num == 2 then
        convert = CCCommonUtilsForLua:call("covertHSBToRGB",190, 0.77, 1.0)
    elseif num == 3 then
        convert = CCCommonUtilsForLua:call("covertHSBToRGB",108, 0.77, 1.0)
    else 
        return
    end
    local picHeight = singleRepeatSpr:getContentSize().height

    local repeatNum = self.viewSize.height / picHeight
    repeatNum = repeatNum + 1
    for i=1,repeatNum do
        local newRepeatSpr = CCCommonUtilsForLua:call("addFilterSprite","UI_UseSkill_picture_blackwhite.png",convert, 0, 1.04, 4.4)
        batchNode:addChild(newRepeatSpr)
        newRepeatSpr:setPositionY(-picHeight * i)
    end
end

function QuickEquipmentDetailTalentView_v2020:onTabChanged(index)
    self.tabNum = index
    local colorTbl = {
        {
            cc.c3b(225,52,52),
            cc.c3b(102,52,50),
        },
        {
            cc.c3b(0,182,227),
            cc.c3b(47,91,96),
        },
        {
            cc.c3b(157,227,0),
            cc.c3b(74,106,25),
        },
    }

    for i = 1, 3 do
        local j = 1
        if i == index then
            self["m_tab"..i]:setEnabled(false)
        else
            self["m_tab"..i]:setEnabled(true)
            j = 2
        end
        self["m_tabTxt"..i]:setColor(colorTbl[i][j])
        self["m_tabValue"..i]:setColor(colorTbl[i][j])
    end
    self:addRepeatBg(index)

    self.m_parNode:removeAllChildren()
    for i=1,3 do
        if nil~= self.m_parNode then
           local particle1 = callItSelfCallFunc(LuaController, "createParticleForLua", "particle/SkillBG_R_"..i)
           if tonumber(nowTab) == tonumber(self.secondTab) then
                particle1 = callItSelfCallFunc(LuaController, "createParticleForLua", "particle/SkillBG_B_"..i)
            elseif tonumber(nowTab) == tonumber(self.thirdTab) then
                particle1 = callItSelfCallFunc(LuaController, "createParticleForLua", "particle/SkillBG_G_"..i)
            end
           if nil ~= particle1 then
               self.m_parNode:addChild(particle1)
               particle1:setPosition(CCPoint(0, 0))
            end
        end
    end
    self.mainNode:removeAllChildren(true)
    local groupInfo = self.talentGroup[index]
    self.m_tipsTxt:setString(getLang(groupInfo.description))

    local skills = groupInfo.skill
    local posStr = groupInfo.position
    local relationStr = groupInfo.relation

    local vectorSkills = string.split(skills, "|")
    local vectorPosStr = string.split(posStr, "|")
    local vectorRelationStr = string.split(relationStr, "|")

    -- 来源为3的是列王传技能，不在天赋界面显示
    for tempIdx = #vectorSkills, 1, -1 do
        if CCCommonUtilsForLua:call("getPropByIdGroup", "sk", vectorSkills[tempIdx], "source") == "3" then
            table.remove(vectorSkills, tempIdx)
        end
    end

    local skillNum = #vectorSkills;
    local i = 1
    local j = 1;

    --计算addcellHeight
    local lastPos = vectorPosStr[#vectorPosStr] --"1;4"
    addCellNum = string.split(lastPos, ";" )[1];--15


    self.mainNode:setContentSize(cc.size(self.m_container:getContentSize().width,cellHeight * addCellNum))
    self.mainNode:setPosition(cc.p(-cellWidth,cellHeight * addCellNum))     
    self.m_scrollView:setContentSize(self.mainNode:getContentSize())
    self.m_scrollView:setContentOffset(cc.p(0,self.m_container:getContentSize().height - self.m_scrollView:getContentSize().height )) 

    self.m_canUseTable = {}
    
    local talent = self:getTalentListById(groupInfo.id) 

    local function updateSkillCell(skillId, level, cell)
        if not talent[skillId] then
            talent[skillId] = 0
        end
        talent[skillId] = talent[skillId] + level
        self.nowSkillId = skillId
        cell:refreshData()
        self:initLogic(true)
        self.hasChanged = true
        self.saveBtn:setEnabled(true)
    end

    local function touchSkillCell(skillId)
        -- local HeroTalentPopUpView = Drequire("game.hero.HeroTalentPopUpView")
        -- local talentUpdate = HeroTalentPopUpView:create(skillId,self.m_heroId,self.m_canUseTable,self.m_nowGroup,{
        --         talent = talent,
        --         leftPoint = self.leftPoint,
        --         onUpdateClick = updateSkillCell,
        --     })
        -- PopupViewController:addPopupView(talentUpdate)
        -- talentUpdate.m_updateBtn:setVisible(false)
        -- talentUpdate.m_maxBtn:setVisible(false)
    end
    while(i < skillNum + 1) do
        -- position="1;4|2;2|2;6|3;4|4;4"         --vectorPosStr[i]
        -- skill="85100|85101|85102|85103|85104" --vectorSkills[i]
        -- relation="85101;85102|85103|85103|85104|85105;85106;85107"  --vectorRelationStr[i]
        --pos坐标
        local posVector = string.split(vectorPosStr[i], ";" );
        local x = posVector[2] * cellWidth
        local y = posVector[1] * -cellHeight

        --skillId
        local skillId = vectorSkills[i]
        

        --self.m_canUseTable --是否可用table表
        local canUse = false

        self.m_canUseTable[tostring(vectorSkills[1])] = true
        if talent ~= nil and talent[skillId] ~= nil  and talent[skillId] == tonumber(CCCommonUtilsForLua:getPropById(skillId,"max_lv")) then
            canUse = true
            if i <= #vectorRelationStr then
                local relationV = string.split(vectorRelationStr[i], ";" );
                if relationV == nil then
                else 
                    for i,v in ipairs(relationV) do
                        if v ~= nil then 
                            self.m_canUseTable[tostring(v)] = canUse
                        end
                    end
                end
            end
        end

        local tabNum = index
        
        local herotalentcell = HeroTalentCell:create(skillId, self.m_heroId, self.m_canUseTable, tabNum,self.m_aniContainer,groupInfo.id, {
            talent = talent,
            touchCellFunc = touchSkillCell,
            })
        self.mainNode:addChild(herotalentcell,-i)
        herotalentcell:setPosition(x,y )
        if self.m_targetSkillId ~= "" and self.m_targetSkillId == skillId then
            for i=0,2 do
                local particle = ParticleController:call("createParticle", "NewPageGuid_"..tostring(i))
                herotalentcell:addChild(particle)
                particle:setPosition(cellContentWidth / 2, cellContentHeight / 2)
            end
            self.m_targetSkillPosY = y
        end

        --cell划线
        --判断releation
        -- relation="85101;85102|85103|85103|85104|85105;85106;85107"  --vectorRelationStr[i]
        local relationV = string.split(vectorRelationStr[i], ";" );
        --分支大于1
        if #relationV > 1 then --分支
            --black
            -- left
            local leftLine = CCLoadSprite:createSprite("UI_Skill_line_01.png")
            leftLine:setAnchorPoint(CCPoint(1,0.5))
            leftLine:setScaleY(0.5)
            leftLine:setScaleX(0.8)
            herotalentcell:addChild(leftLine)
            leftLine:setPositionX(cellContentWidth / 2)

            --right
            local rightLine = CCLoadSprite:createSprite("UI_Skill_line_01.png")
            rightLine:setAnchorPoint(CCPoint(0,0.5))
            rightLine:setScaleY(0.5)
            rightLine:setScaleX(0.8)
            herotalentcell:addChild(rightLine)
            rightLine:setPositionX(cellContentWidth / 2)

            --color
            -- left
            local leftLine = CCLoadSprite:createSprite("UI_Skill_line_03.png")
            leftLine:setAnchorPoint(CCPoint(1,0.5))
            leftLine:setScaleY(0.5)
            leftLine:setScaleX(0.8)
            herotalentcell:addChild(leftLine)
            leftLine:setPositionX(cellContentWidth / 2)
            leftLine:setTag(3)

            --right
            local rightLine = CCLoadSprite:createSprite("UI_Skill_line_03.png")
            rightLine:setAnchorPoint(CCPoint(0,0.5))
            rightLine:setScaleY(0.5)
            rightLine:setScaleX(0.8)
            herotalentcell:addChild(rightLine)
            rightLine:setPositionX(cellContentWidth / 2)
            rightLine:setTag(4)

            --flower
            local flower = CCLoadSprite:createSprite("UI_Skill_line_02.png")
            herotalentcell:addChild(flower)
            flower:setPositionX(cellContentWidth / 2)

            --flower
            local flower = CCLoadSprite:createSprite("UI_Skill_line_02.png")
            herotalentcell:addChild(flower)
            flower:setPositionX(-rightLine:getContentSize().width * 0.8 + cellContentWidth / 2 + 3)

            --flower
            local flower = CCLoadSprite:createSprite("UI_Skill_line_02.png")
            herotalentcell:addChild(flower)
            flower:setPositionX(rightLine:getContentSize().width * 0.8 + cellContentWidth / 2 - 3)

        elseif #relationV == 1 then--后缀拐弯
        -- position="1;4|2;2|2;6|3;4|4;4"         --vectorPosStr[i]
        -- skill="85100|85101|85102|85103|85104" --vectorSkills[i]
        -- relation="85101;85102|85103|85103|85104|85105;85106;85107"  --vectorRelationStr[i]
        --遍历
            for a,b in ipairs(vectorSkills) do
                if tonumber(b) == tonumber(relationV[1]) then -- a=4
                    local nextPosX = string.split(vectorPosStr[a],";")[2]
                    if nextPosX ~= posVector[2] then 
                        --划线right
                        if nextPosX > posVector[2] then 
                            --right
                            local rightLine = CCLoadSprite:createSprite("UI_Skill_line_01.png")
                            rightLine:setAnchorPoint(CCPoint(0,0.5))
                            rightLine:setScaleY(0.5)
                            rightLine:setScaleX(0.8)
                            herotalentcell:addChild(rightLine)
                            rightLine:setPositionX(cellContentWidth / 2)

                            --color
                            local rightLine = CCLoadSprite:createSprite("UI_Skill_line_03.png")
                            rightLine:setAnchorPoint(CCPoint(0,0.5))
                            rightLine:setScaleY(0.5)
                            rightLine:setScaleX(0.8)
                            herotalentcell:addChild(rightLine)
                            rightLine:setPositionX(cellContentWidth / 2)
                            rightLine:setTag(4)

                             --flower
                            local flower = CCLoadSprite:createSprite("UI_Skill_line_02.png")
                            herotalentcell:addChild(flower)
                            flower:setPositionX(cellContentWidth / 2 + 3)

                            --flower
                            local flower = CCLoadSprite:createSprite("UI_Skill_line_02.png")
                            herotalentcell:addChild(flower)
                            flower:setPositionX(rightLine:getContentSize().width * 0.8 + cellContentWidth / 2 - 3)

                        else --left
                            local leftLine = CCLoadSprite:createSprite("UI_Skill_line_01.png")
                            leftLine:setAnchorPoint(CCPoint(1,0.5))
                            leftLine:setScaleY(0.5)
                            leftLine:setScaleX(0.8)
                            herotalentcell:addChild(leftLine)
                            leftLine:setPositionX(cellContentWidth / 2)

                            --color
                            local leftLine = CCLoadSprite:createSprite("UI_Skill_line_03.png")
                            leftLine:setAnchorPoint(CCPoint(1,0.5))
                            leftLine:setScaleY(0.5)
                            leftLine:setScaleX(0.8)
                            herotalentcell:addChild(leftLine)
                            leftLine:setPositionX(cellContentWidth / 2)
                            leftLine:setTag(3)

                             --flower
                            local flower = CCLoadSprite:createSprite("UI_Skill_line_02.png")
                            herotalentcell:addChild(flower)
                            flower:setPositionX(cellContentWidth / 2 + 3)
                        end
                    end
                end
            end
        end        

        --上下线
        local linePointX = cellContentWidth / 2 
        local linePointY = cellContentHeight / 2
        local linePoint = CCPoint(linePointX,linePointY)
        --up
        if i == 1 then--最上面的cell不划线
        else 
            --现在的cell xy已知
            local upLine = CCLoadSprite:createSprite("UI_Skill_line_01.png")
            upLine:setAnchorPoint(CCPoint(0,0.5))
            upLine:setScale(0.6)
            upLine:setRotation(-90)
            upLine:setPosition(linePoint)
            herotalentcell:addChild(upLine,-999)

            --color
            local upLine = CCLoadSprite:createSprite("UI_Skill_line_03.png")
            upLine:setAnchorPoint(CCPoint(0,0.5))
            upLine:setScale(0.6)
            upLine:setRotation(-90)
            upLine:setPosition(linePoint)
            herotalentcell:addChild(upLine,-999)
            upLine:setTag(1)
            
        end
        --down
        if i == skillNum then--最下面的cell不划线
        else
            local downLine = CCLoadSprite:createSprite("UI_Skill_line_01.png")
            downLine:setAnchorPoint(CCPoint(0,0.5))
            downLine:setScale(0.6)
            downLine:setRotation(90)
            downLine:setPosition(linePoint)
            herotalentcell:addChild(downLine,-999)

            --color
            local downLine = CCLoadSprite:createSprite("UI_Skill_line_03.png")
            downLine:setAnchorPoint(CCPoint(0,0.5))
            downLine:setScale(0.6)
            downLine:setRotation(90)
            downLine:setPosition(linePoint)
            herotalentcell:addChild(downLine,-999)
            downLine:setTag(2)
        end

        --线隐藏逻辑
        if nil == self.m_canUseTable[tostring(skillId)]  then --未解锁
            for i=1,4 do
                local line = herotalentcell:getChildByTag(i)
                if line ~= nil then
                    line:setVisible(false)
                end
            end
        else--解锁
            if talent ~= nil and nil ~= talent[skillId] and tonumber(talent[skillId]) == tonumber(CCCommonUtilsForLua:getPropById(skillId,"max_lv")) then--满
  
            else
                for i=2,4 do
                    local line = herotalentcell:getChildByTag(i)
                    if line ~= nil then
                        line:setVisible(false)
                    end
                end
            end
        end

        -- 动画模块
          --当前cell动作  
        if tonumber(self.nowSkillId) == tonumber(skillId) and talent[self.nowSkillId] ~= nil and tonumber(talent[self.nowSkillId]) == tonumber(CCCommonUtilsForLua:getPropById(self.nowSkillId,"max_lv")) then
            for i=2,4 do
                local line = herotalentcell:getChildByTag(i)
                if line ~= nil then
                    line:setVisible(true)
                    --action
                    line:setScale(0.1)
                    local scaleAct = cc.ScaleTo:create(1,0.8,0.5)
                    if i == 2 then

                        line:setScale(0.1)
                        scaleAct = cc.ScaleTo:create(1,0.6,0.6)
                    end
                    
                    line:runAction(scaleAct)
                end
            end
        end

        --下一个cell动作
        -- position="1;4|2;2|2;6|3;4|4;4"         --vectorPosStr[i]
        -- skill="85100|85101|85102|85103|85104" --vectorSkills[i]
        -- relation="85101;85102|85103|85103|85104|85105;85106;85107"  --vectorRelationStr[i]
        --遍历
        if talent ~= nil and talent[self.nowSkillId] ~= nil and tonumber(talent[self.nowSkillId]) == tonumber(CCCommonUtilsForLua:getPropById(self.nowSkillId,"max_lv")) then
             for a,b in ipairs(vectorSkills) do
                if tonumber(b) == tonumber(self.nowSkillId) then
                    local nextSkills = string.split(vectorRelationStr[a],";")
                    for c,d in ipairs(nextSkills) do--"85101;85102"
                        if tonumber(d) == tonumber(skillId) then
                            local line = herotalentcell:getChildByTag(1)
                            if line ~= nil then
                                line:setVisible(true)
                                --action
                                
                                line:setScale(0.1)
                                scaleAct = cc.ScaleTo:create(1,0.6,0.6)
                                
                                line:runAction(scaleAct)
                                --粒子效果
                                for i=1,8 do
                                    if nil~= herotalentcell then
                                       local particle1 = callItSelfCallFunc(LuaController, "createParticleForLua", "particle/ScienceOut_"..i)
                                       
                                       if nil ~= particle1 then
                                           herotalentcell:addChild(particle1)
                                           particle1:setPosition(CCPoint(cellContentWidth / 2, cellContentHeight / 2))
                                        end
                                    end
                                end

                            end
                        end
                    end
                end
            end
        end
        
        i = i + 1
    end
end

function QuickEquipmentDetailTalentView_v2020:reset()
    local selectMapIdx = QuickEquipmentController_v2020.getInstance():getSettingSkillIndex()
    if selectMapIdx == self.selectMapIdx then
        return
    end

    if selectMapIdx == 0 then
        -- 没配置过天赋页，重置回第一个页签
        selectMapIdx = 1
    end
    self:onSkillChangeImpl(selectMapIdx)
end

function QuickEquipmentDetailTalentView_v2020:saveData()
    if self.hasChanged then
        local general = GlobalData:call("shared"):getProperty("generals")
        local generalInfo = table.firstvalue(general)
        if generalInfo then
            -- 当前设置的天赋页
            local skillMap = generalInfo:getProperty("generalSkillMaps")
            local changeToNo = true
            local firstV = skillMap[self.selectMapIdx-1]
            if firstV ~= nil then
                for k, v in pairs(firstV) do
                    for p, q in pairs(v) do
                        if q and q:getProperty("level") > 0 then
                            changeToNo = false
                            break
                        end
                    end
                    if changeToNo == false then
                        break
                    end
                end
            end

            if changeToNo then
                YesNoDialog:call("showYesDialog", getLang("137655"))
                return
            end
        end

        QuickEquipmentController_v2020.getInstance():saveTalentData(self.m_heroId, self.selectMapIdx)
        self.hasChanged = false
        self.saveBtn:setEnabled(false)
    end
end

function QuickEquipmentDetailTalentView_v2020:checkChanged()
    return self.hasChanged
end

return QuickEquipmentDetailTalentView_v2020

