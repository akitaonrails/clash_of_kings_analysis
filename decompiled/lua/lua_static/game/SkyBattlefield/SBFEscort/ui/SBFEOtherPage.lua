local SBFEOtherPage = class("SBFEOtherPage", cc.Layer)

local skyController = require("game.SkyBattlefield.SBFInnerController.SkyBattlefieldController")

local FilterType = 
{
    --全部
    All = 1,

    Ally = 2,

    Enemy = 3,

    Seized = 4,
    --等级I
    -- Type1 = 4,
    -- --等级II
    -- Type2 = 5,
    -- --等级III
    -- Type3 = 6,
    -- --等级IV
    -- Type4 = 7,
    -- --等级V
    -- Type5 = 8,
}

local FilterDialog =
{
    --全部
    "41576027",
    --我方
   "52525330",
    --敌方
    "52525329",
    "360480",
    --行脚商人
    -- "41576009",
    -- --一般商旅
    -- "41576010",
    -- --普通商旅
    -- "41576011",
    -- --高级商旅
    -- "41576012",
    -- --豪商巨贾
    -- "41576013",
}

--品质优先(等级 > 颜色)
local function sortByQuality(c1, c2)
    if c1 and c2 then
        local _type1 = CCCommonUtilsForLua:call("getPropByIdGroup", "sky_bodyguard_level", c1.configId, "type")
        local _type2 = CCCommonUtilsForLua:call("getPropByIdGroup", "sky_bodyguard_level", c2.configId, "type")
        if _type1 == _type2 then
            local color1 = CCCommonUtilsForLua:call("getPropByIdGroup", "sky_bodyguard_level", c1.configId, "color")
            local color2 = CCCommonUtilsForLua:call("getPropByIdGroup", "sky_bodyguard_level", c2.configId, "color")
            return color2 < color1
        else
            return _type1 < _type2
        end
    else
        return false
    end
end

--仇人优先(仇人 > 盟友 > 品质)
local function sortByRelation(c1, c2)
    local playerInfo = GlobalData:call("getPlayerInfo")
    local selfAllianceId = playerInfo:call("getAllianceId")

    if c1 and c2 then
        local isEnemy1 = c1.enemy
        local isEnemy2 = c1.enemy
        if isEnemy1 == isEnemy2 then
            local isAlly1 = (selfAllianceId ~= "" and selfAllianceId == c1.allianceId) and 1 or 0
            local isAlly2 = (selfAllianceId ~= "" and selfAllianceId == c2.allianceId) and 1 or 0 
            if isAlly1 == isAlly2 then
                return sortByQuality(c1, c2)
            else
                return isAlly2 < isAlly1
            end
        else
            return isEnemy2 < isEnemy1
        end
    else
        return false
    end
end

function SBFEOtherPage:create(parentSize)
    local page = SBFEOtherPage.new()
    Drequire("game.SkyBattlefield.SBFEscort.ui.SBFEOtherPage_ui"):create(page, 0, parentSize)
    if page:initPage() then return page end
end

function SBFEOtherPage:ctor()
    self.filter = FilterType.All
    self.showData = {}
    self.ctrl =  SBFEController.getInstance()
end

function SBFEOtherPage:initPage()
    registerTouchHandler(self)
    self:setSwallowsTouches(false)

    local filterDialog = FilterDialog[self.filter]
    self.ui.m_checkText:setString(getLang(filterDialog))

    for index, dialog in ipairs(FilterDialog) do
        if self.ui["m_boxText" .. index] then
            self.ui["m_boxText" .. index]:setString(getLang(dialog))
        end
    end

    self.ctrl:reqOtherData()

    return true
end

function SBFEOtherPage:refreshPage(dict)
    local data = dictToLuaTable(dict)
    
    self.othersData = data.others or {}
    self.path = data.path
    self.scout = data.scout
    self:refreshText()
    self:refreshList()
    self:checkGuide()
end 

function SBFEOtherPage:refreshText()
    local path = self.ctrl:getPath(atoi(self.path))
    self.ui.m_text2:setString(getLang("41576024") .. path)

    local scout = splitString(self.scout, ";")
    local scoutStr = table.concat(scout, ",")
    if not scoutStr then scoutStr = "" end
    if scoutStr == "nil" then scoutStr = "" end
    self.ui.m_text3:setString(getLang("41576025") .. scoutStr)
end

function SBFEOtherPage:refreshList()
    self.ui.m_checkBoxNode:setVisible(false)

    local filterDialog = FilterDialog[self.filter]
    self.ui.m_checkText:setString(getLang(filterDialog))
    self.ui.m_checkText:setVisible(true)
    self.ui.m_checkSp:setVisible(true)
    
    self:generateData()
    self.ui:setTableViewDataSource("m_listView", self.showData or {})
end

function SBFEOtherPage:generateData()
    if self.filter == FilterType.All then
        self.showData = clone(self.othersData)
        table.sort(self.showData, sortByRelation)
    elseif self.filter == FilterType.Enemy then
        self.showData = self:getEnemyData()
        table.sort(self.showData, sortByQuality)
    elseif self.filter == FilterType.Seized then
        self.showData = self:getSeizedData()
        table.sort(self.showData, sortByQuality)
    elseif self.filter == FilterType.Ally then
        self.showData = self:getAllyData()
        table.sort(self.showData, sortByQuality)
    -- elseif self.filter == FilterType.Type1 then
    --     self.showData = self:getLvData(1)
    --     table.sort(self.showData, sortByQuality)
    -- elseif self.filter == FilterType.Type2 then
    --     self.showData = self:getLvData(2)
    --     table.sort(self.showData, sortByQuality)
    -- elseif self.filter == FilterType.Type3 then
    --     self.showData = self:getLvData(3)
    --     table.sort(self.showData, sortByQuality)
    -- elseif self.filter == FilterType.Type4 then
    --     self.showData = self:getLvData(4)
    --     table.sort(self.showData, sortByQuality)
    -- elseif self.filter == FilterType.Type5 then
    --     self.showData = self:getLvData(5)
    --     table.sort(self.showData, sortByQuality)
    else
        self.showData = clone(self.othersData)
        table.sort(self.showData, sortByRelation)
    end
end

function SBFEOtherPage:getEnemyData()
    local showData = {}
    local myCampId = tonumber(skyController.getInstance().myCampId) 
    for _, data in ipairs(self.othersData) do
        if data.enemy == "1" or myCampId  ~= tonumber(data.campId) then
            table.insert(showData, data)
        end
    end

    return showData
end


function SBFEOtherPage:getSeizedData()
    local showData = {}
    local myCampId = tonumber(skyController.getInstance().myCampId) 
    for _, data in ipairs(self.othersData) do
        if  myCampId  == tonumber(data.campId) and data.state == "4" then
            table.insert(showData, data)
        end
    end

    return showData
end

function SBFEOtherPage:getAllyData()
    local showData = {}


    
    local myCampId = tonumber(skyController.getInstance().myCampId) 

    for _, data in ipairs(self.othersData) do
        if myCampId  == tonumber(data.campId) then
            table.insert(showData, data)
        end
    end

    return showData
end

function SBFEOtherPage:getLvData(speType)
    local showData = {}
    for _, data in ipairs(self.othersData) do
        local _type = CCCommonUtilsForLua:call("getPropByIdGroup", "sky_bodyguard_level", data.configId, "type")
        if atoi(_type) == atoi(speType) then
            table.insert(showData, data)
        end
    end

    return showData
end

function SBFEOtherPage:refreshListView()
    self.ctrl:reqOtherData()
end

function SBFEOtherPage:onEnterFrame(dt)
    local actObj = ActivityController:call("getActObj", "57721")
    if actObj then
        local tickStr = actObj:call("getGameTickStr")
        self.ui.m_text1:setString(tickStr)
    else
        self.ui.m_text1:setVisible(false)
    end
end

function SBFEOtherPage:onEnter()
    self:onEnterFrame(0)
    local function update(dt) self:onEnterFrame(dt) end
    self.entry = self:getScheduler():scheduleScriptFunc(update, 1, false)
    registerScriptObserver(self, self.refreshPage, "SKY_COMMERCIAL_OTHER_PAGE")
    registerScriptObserver(self, self.refreshListView, "COMMERCIAL_SAVEREFRESH")
    
end

function SBFEOtherPage:onExit()
    self:getScheduler():unscheduleScriptEntry(self.entry)
    unregisterScriptObserver(self, "SKY_COMMERCIAL_OTHER_PAGE")
    unregisterScriptObserver(self, "COMMERCIAL_SAVEREFRESH")
end

function SBFEOtherPage:onTouchBegan(x, y)

    return true
end

function SBFEOtherPage:onTouchEnded(x, y)
    self.ui.m_checkText:setVisible(true)
    self.ui.m_checkSp:setVisible(true)
    self.ui.m_checkBoxNode:setVisible(false)
end

function SBFEOtherPage:onClickInfo()
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("52661357"))
    PopupViewController:call("addPopupView", view)
end

function SBFEOtherPage:onClickCheckBox()
    self.ui.m_checkText:setVisible(false)
    self.ui.m_checkSp:setVisible(false)
    self.ui.m_checkBoxNode:setVisible(true)
end

function SBFEOtherPage:onClickFilter1()
    self.filter = FilterType.All
    self:refreshList()
end

function SBFEOtherPage:onClickFilter2()
    self.filter = FilterType.Ally
    self:refreshList()
end

function SBFEOtherPage:onClickFilter3()
    self.filter = FilterType.Enemy
    self:refreshList()
end

function SBFEOtherPage:onClickFilter4()
    self.filter = FilterType.Seized
    self:refreshList()
end

-- function SBFEOtherPage:onClickFilter5()
--     self.filter = FilterType.Type2
--     self:refreshList()
-- end

-- function SBFEOtherPage:onClickFilter6()
--     self.filter = FilterType.Type3
--     self:refreshList()
-- end

-- function SBFEOtherPage:onClickFilter7()
--     self.filter = FilterType.Type4
--     self:refreshList()
-- end

function SBFEOtherPage:getGuideNode(key)
    if key == "commercial_jump" then
        local cell = self.ui.m_listView:cellAtIndex(0)
        if cell then
            return cell:getGuideNode()
        end
    end
end

function SBFEOtherPage:checkGuide()
    if #self.showData > 0 then self.ctrl:jumpGuide() end
end

function SBFEOtherPage:onClickRefresh()
    self.ctrl:reqOtherData()

    local cdTime = 5
    self.ui.m_refreshBtn:setEnabled(false)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_refreshBtn, tostring(cdTime))

    local delay = cc.DelayTime:create(1)
    local function reset()
        cdTime = cdTime - 1
        if cdTime == 0 then
            self.ui.m_refreshBtn:setEnabled(true)
            self.ui.m_refreshBtn:stopAllActions()
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_refreshBtn, getLang("41576215"))
        else
            self.ui.m_refreshBtn:setEnabled(false)
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_refreshBtn, tostring(cdTime))
        end
    end
    local callFunc = cc.CallFunc:create(reset)
    local seq = cc.Sequence:create(delay, callFunc)
    local forever = cc.RepeatForever:create(seq)
    self.ui.m_refreshBtn:runAction(forever)
end

return SBFEOtherPage
