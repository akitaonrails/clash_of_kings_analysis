-- @Author:fenghaibin 
-- @Date: 2022-03-30
-- @Description: 龙技能鉴赏-以进阶分类
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local DragonSkillUtils = Drequire('game.NewDragon.DragonSkillUtils')
local DragonSkillAppreciate = class("DragonSkillAppreciate", PopupBaseView)
local CELL_NUM = 4
function DragonSkillAppreciate:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"DragonSkillAppreciate.ccbi",0,nil,true,
    {'onClickPage1','onClickPage2','onClickPage3'})
	self:initView()
end

function DragonSkillAppreciate:initView()
    self.subType = EDragonSkillType.Battle
    self:initTableView()
    self:initStaticTxt()
    self.m_skillTotalVec = CCCommonUtilsForLua:getGroupByKey("dragon_skill")
    self.m_ownSkillItemData = self:getMgrIns():getAllObtainXmlId()
    self:refreshView()
end

function DragonSkillAppreciate:initStaticTxt()
    local buttonTextArr = {
        {self.ui.m_pageBtn1, getLang('128000')},
        {self.ui.m_pageBtn2, getLang('128001')},
        {self.ui.m_pageBtn3, getLang('128002')},
	}
	for _,v in ipairs(buttonTextArr) do
		CCCommonUtilsForLua:setButtonTitle(v[1], v[2])
	end
end

function DragonSkillAppreciate:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.NewDragon.DragonSkillAdvanced.DragonSkillAdvancedMgr").getInstance()
    end
    return self.m_mgrIns
end

function DragonSkillAppreciate:onEnter()
    self.ui.m_titleTxt:setString(getLang('350201'))
    UIComponent:call("showPopupView", 1)
    self:call("showCloseBtn", true)
end

function DragonSkillAppreciate:onExit()
    self:call("showCloseBtn", false)
end

function DragonSkillAppreciate:refreshView()
    local skillTotalVec = self.m_skillTotalVec
    local ownSkillItemData = self.m_ownSkillItemData
    local cellData = {}
    local advancedTbl = {}
    local commonDragonSkill = {}
    if not table.isNilOrEmpty(skillTotalVec) then
        for k,v in pairs(skillTotalVec) do
            --临时处理：默认为战斗
            local subtype = v.subtype and atoi(v.subtype) or 1
            if subtype == self.subType and (v.isShowInList and v.isShowInList == "1") then
                v.is_obtain = ownSkillItemData[v.id] or 0
                local advanced_level = atoi(v.advanced_level)
                if advanced_level > 0 then
                    if not advancedTbl[advanced_level] then
                        advancedTbl[advanced_level] = {}
                    end
                    table.insert(advancedTbl[advanced_level], v)
                else
                    table.insert(commonDragonSkill, v)
                end
            end
        end
        local titleStr = {"52512322","52512662","52512876","52792001","672753","52247929"}
        for i=#advancedTbl,1,-1 do
            local tbl = advancedTbl[i]
            if not table.isNilOrEmpty(tbl) then
                local typeKey = titleStr[i]
                table.insert(cellData, {isTitle=true,typeKey=getLang(titleStr[i])})
            end
            self:parseToCellData(cellData, tbl)
        end
        table.insert(cellData, {isTitle=true,typeKey=getLang('52512321')})
        self:parseToCellData(cellData, commonDragonSkill)
    end
    self.m_data = cellData
    self:setTableViewDataSource("m_contentTable", cellData)
end

function DragonSkillAppreciate:parseToCellData(cellData, data)
    if table.isNilOrEmpty(data) or not cellData  then
        return
    end
    table.sort(data, function(a, b)
        if a.quality ~= b.quality then
            return a.quality > b.quality
        else
            return a.id > b.id
        end
    end)
    local row_num = math.ceil(#data/CELL_NUM)
    for row = 1, row_num do
        local groupData = {}
        local startIdx = (row - 1) * CELL_NUM
        for i = 1, CELL_NUM do
            local dataIdx = startIdx + i
            local tmpData = data[dataIdx]
            if tmpData then
                table.insert(groupData, tmpData)
            end
        end
        table.insert(cellData, groupData)
    end
end

function DragonSkillAppreciate:initTableView()
	TableViewSmoker:createView(self.ui, "m_contentTable", 
	"game.NewDragon.DragonSkillAdvanced.DragonSkillAppreciateCell", 
	cc.SCROLLVIEW_DIRECTION_VERTICAL, 5, "DragonSkillAppreciateCell")
end

function DragonSkillAppreciate:cellSizeForTable(tab, idx)
    local luaIdx = idx + 1
    if self.m_data and self.m_data[luaIdx].isTitle then
        return 640, 50
    end
    return 640, 130
end

function DragonSkillAppreciate:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end


function DragonSkillAppreciate:onClickPage1()
    self.ui.m_pageBtn1:setEnabled(false)
    self.ui.m_pageBtn2:setEnabled(true)
    self.ui.m_pageBtn3:setEnabled(true)

    self.subType = EDragonSkillType.Battle
    self:refreshView()
end

function DragonSkillAppreciate:onClickPage2()
    self.ui.m_pageBtn1:setEnabled(true)
    self.ui.m_pageBtn2:setEnabled(false)
    self.ui.m_pageBtn3:setEnabled(true)

    self.subType = EDragonSkillType.Develop
    self:refreshView()
end

function DragonSkillAppreciate:onClickPage3()
    self.ui.m_pageBtn1:setEnabled(true)
    self.ui.m_pageBtn2:setEnabled(true)
    self.ui.m_pageBtn3:setEnabled(false)

    self.subType = EDragonSkillType.Assist
    self:refreshView()
end

return DragonSkillAppreciate
