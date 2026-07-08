-- @Author:fenghaibin 
-- @Date: 2022-05-13
-- @Description: 外来文明科技 主页面

local ForeignCiviTechView = class("ForeignCiviTechView", PopupBaseView)
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
function ForeignCiviTechView:ctor()
    CCLoadSprite:call("doResourceByCommonIndex", 4, true)
    CCLoadSprite:call("doResourceByCommonIndex", 5, true)
    CCLoadSprite:call("doResourceByCommonIndex", 11, true)
    CCLoadSprite:call("doResourceByCommonIndex", 105, true)
    CCLoadSprite:call("doResourceByCommonIndex", 306, true)
    CCLoadSprite:call("doResourceByCommonIndex", 500, true)
    CCLoadSprite:call("doResourceByCommonIndex", 502, true)
    CCLoadSprite:call("doResourceByCommonIndex", 505, true)
    CCLoadSprite:call("loadDynamicResourceByName", "buildExtension_face")
    CCLoadSprite:call("loadDynamicResourceByName", "NightCity_face")
    CCLoadSprite:call("loadDynamicResourceByName", "ForeignCiviTech0_face")
    CCLoadSprite:call("loadDynamicResourceByName", "ForeignCiviTech_face")
    CCLoadSprite:call("loadDynamicResourceByName", "ForeignCiviTech2_face")
    CCLoadSprite:call("loadDynamicResourceByName", "ForeignCiviTech3_face")
    CCLoadSprite:call("loadDynamicResourceByName", "ForeignCiviTechNight_face")
    CCLoadSprite:call("loadDynamicResourceByName", "ForeignCiviTechAtlantis_face")
    CCLoadSprite:call("loadDynamicResourceByName", "ForeignCiviTechHolyLand_face")
    utils.getExtendClass( "Template_ui" ):create(self,"ForeignCiviTechView.ccbi",0,nil,true,
    {'onClickGoBtn'})
	self:initView()
end

function ForeignCiviTechView:initView()
    ForeignCiviTechController:getEvent('endCDSearchEvent'):add(self.refreshTreeRootNodes,self)
    self:initTableView()
    self:refreshView()
    self:setSwtich(1)
    return true
end

function ForeignCiviTechView:refreshTreeRootNodes()
    local nodePosTbl = {
        [0] = {{100, -100}},
        [1] = {{-2,293},{-190,30},{190,30},{-2,-222}},
        [2] = {{-120,290},{120,290},{-190,30},{190,30}},
        [3] = {{-222,-28},{227,-28},{-125,-208},{120,-205}},
        [4] = {{-5,253},{-229,-116},{-5,-336},{231,-116}},
    }
    self.ui.m_treeRootNode:removeAllChildren()
    self.m_treeRootNodesTbl = {}

    local curCiviType = self.m_civiTypes[self.m_curSelectType]
    local curPosData = nodePosTbl[tonumber(curCiviType)]
    local chapterIds = ForeignCiviTechController:getValidChaperIdsByCiviType(curCiviType)
    for i=1, #curPosData do
        local _node = Drequire('game.ForeignCiviTech.ForeignCiviTechNode'):create()
        local nodeData = {
            civiType = curCiviType,
            chapterId = chapterIds[i],
        }
        _node:refreshCell(nodeData, i)
        _node:setPosition(ccp(curPosData[i][1], curPosData[i][2]))
        self.ui.m_treeRootNode:addChild(_node)
        table.insert(self.m_treeRootNodesTbl, _node)
    end

    local data = ForeignCiviTechController:getCurResearchingTechData()
    self.ui.m_tipBtn:setVisible(not table.isNilOrEmpty(data))
    self:refreshPage()
end

function ForeignCiviTechView:refreshPage()
    local nodeBgTbl = {
        [0] = 
        {
            {self.ui.m_typeBg, "xinwenming_chuanchengBG.png"},
            {self.ui.m_typeMidBg, ""},
            {self.ui.m_topTxtSpr, "xinwenming_chuancheng_biaotikuang.png"}
        },
        [1] =
        {
            {self.ui.m_typeBg,"ForeignCiviTech_viewBg.png"},
            {self.ui.m_typeMidBg, "ForeignCiviTech_swBg1.png"},
            {self.ui.m_topTxtSpr, "night_task_title.png"}
        },
        [2] =
        {
            {self.ui.m_typeBg,"xinwenming_ytldsjinengBG.png"},
            {self.ui.m_typeMidBg, "xinwenming_ytldsshibei.png"},
            {self.ui.m_topTxtSpr, "xinwenming_ytldsbiaotikuang.png"},
        },
        [3] =
        {
            {self.ui.m_typeBg,"xinwenming_aidaBG.png"},
            {self.ui.m_typeMidBg, "xinwenming_aidashibei.png"},
            {self.ui.m_topTxtSpr, "xinwenming_aidabiaotikuang.png"},
        },
        [4] =
        {
            {self.ui.m_typeBg,"ForeignCiviTechHolyLand_bg.png"},
            {self.ui.m_typeMidBg, "ForeignCiviTechHolyLand_bg2.png"},
            {self.ui.m_topTxtSpr, "ForeignCiviTechHolyLand_line_bg.png"},
        },
    }
    local defalutValue = nodeBgTbl[1]
    local curCiviType = tonumber(self.m_civiTypes[self.m_curSelectType])
    local curTypeData = nodeBgTbl[curCiviType]
    --local curTypeData = nodeBgTbl[self.m_curSelectType]
    
    if curTypeData then
        for k,v in ipairs(curTypeData) do
            v[1]:setVisible(v[2] ~= "")
            utils.resetSpriteFrame(v[1], v[2], defalutValue[k][2] )
        end
    end
    
    utils.formatBgSprite(self.ui.m_typeBg)
end

function ForeignCiviTechView:refreshView()
    local civiTypes = ForeignCiviTechController:getValidCiviTypes()
    self.m_civiTypes = civiTypes
    self:refreshTableView()
end

function ForeignCiviTechView:refreshTableView()
    local civiTypes = self.m_civiTypes
    local cellData = {}

    for _, civiType in ipairs(civiTypes) do
        local tmpData = {
            parView = self,
            civiType = civiType,
        }
        table.insert(cellData, tmpData)
    end
    table.insert(cellData, {})
    local offset = self.ui.m_contentTable:getContentOffset()
    self:setTableViewDataSource("m_contentTable", cellData)
    if not self.m_hadInit then
        self.m_hadInit = true
    else
        self.ui.m_contentTable:setContentOffset(offset)
    end
end

function ForeignCiviTechView:initTableView()
	TableViewSmoker:createView(self.ui, 
		"m_contentTable", 
		"game.ForeignCiviTech.ForeignCiviTechCell", 
		cc.SCROLLVIEW_DIRECTION_HORIZONTAL, 
        6, "ForeignCiviTechCell")
end

function ForeignCiviTechView:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self.ui, tvName, data)
end

function ForeignCiviTechView:onCleanup()
    ForeignCiviTechController:getEvent('endCDSearchEvent'):remove(self.refreshTreeRootNodes,self)
end

function ForeignCiviTechView:onEnter()
    self.ui.m_titleTxt:setString(getLang('52247191'))
    UIComponent:call("showPopupView", 1)
    if self.m_notFirtEnter then
        self:refreshTreeRootNodes()
    else
        self.m_notFirtEnter = true
    end
end

function ForeignCiviTechView:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "useMultySpeed_ForeignCiviTech")
end

function ForeignCiviTechView:setSwtich( index )
    if index == self.m_curSelectType then
        return
    end
    self.m_curSelectType = index
    self:refreshTreeRootNodes()
    self:refreshTableView()
    local name = ForeignCiviTechController:getCiviNameByCiviType(self.m_civiTypes[index])
    self.ui.m_switchTxt:setString(getLang(name))
end

function ForeignCiviTechView:onClickGoBtn( )
	local data = ForeignCiviTechController:getCurResearchingTechData()
	if nil == data then
		return
	end
    local view = Drequire("game.ForeignCiviTech.ForeignCiviTechUpView"):create( data.itemId )
    PopupViewController:call("addPopupView", view)
end

return ForeignCiviTechView
