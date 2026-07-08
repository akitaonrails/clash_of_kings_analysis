-- @Author: yanwei
-- @Date: 2021-06-07 16:13:43
-- @Last Modified by:   yanwei
-- @Last Modified time: 2021-06-07 16:13:43
-- 建筑详情
local NCBuildResCell = Drequire('game.NightCity.building.NCBuildResCell')
local _detailCellH = 50
local buildDetailConfig = nil
local TREAT_ARMY = 2

local NCFunbuildView = class('NCFunbuildView', function()
    return ArcPopupBaseView:call("create", 3)
end)

function NCFunbuildView:create(buildingKey)
    local view = NCFunbuildView.new()
    utils.getExtendClass( "Template_ui" ):create(view,"NCFunbuildView.ccbi",1,nil,true,
        {'onInfoBtnClick'})
    if view:initView(buildingKey) then
        return view
    end
end

function NCFunbuildView:initView(buildingKey)
    self.m_buildingKey = buildingKey
    self.m_info = NCFunBuildController:getInstance():getBuildInfoByBuildingkey(buildingKey)

    self.ui.m_btnNode:setVisible(false)
    self.ui.m_nameLabel:setString(_lang(self.m_info:getProperty('name')))
    local title = getLang("102272", self.m_info:getProperty('level'))

    local buildType = self.m_info:getProperty('type')
    if(FunBuildController:call("checkOpenUpstar", buildType)) then
        local starNum = self.m_info:getProperty('starNum')
        if(starNum >= 1) then
            title = _lang("160001")..' '..starNum   --160001=荣耀
        end
    end
    self.ui.m_lvLabel:setString(title)
    self.ui.m_nextLvLabel:setString("")
    self.ui.m_nextLabel:setString("")
    self.ui.m_upBtnMsgLabel:setString(_lang("102105")) --more info
    self.ui.m_btnMsgLabel:setString(_lang("102121")) --destroy
    
    self:createDescScrollView()
    self:createContentScrollView()

    self:updateContent()

    self:getRGBAProtocols()

    return true
end

function NCFunbuildView:getRGBAProtocols(  )
    local tmpVec = self.ui.m_mainNode:getChildren()
    for i = 1,#tmpVec do
        local fadeIn = cc.FadeIn:create(0.5);
        tmpVec[i]:runAction(fadeIn)
    end
end

function NCFunbuildView:createDescScrollView()
    -- 描述的scrollview
    local desLabelSize = self.ui.m_nextMsgNode:getContentSize()
    local scrollView = CCScrollView:create(desLabelSize)
    self.ui.m_nextMsgNode:addChild(scrollView)
    self.ui.m_nextMsgLabel:setVisible(false)
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)

    local scrollNode = CCNode:create()
    scrollView:setContainer(scrollNode)
    local descLabel = cc.Label:createWithSystemFont("", "Helvetica", 20);
    descLabel:setColor(cc.c3b(242, 165, 87))
    descLabel:setDimensions(desLabelSize.width, 0)
    descLabel:setAnchorPoint(ccp(0, 0))
    descLabel:setColor(self.ui.m_nextMsgLabel:getColor())
    descLabel:setSystemFontSize(self.ui.m_nextMsgLabel:getSystemFontSize())

    local building_Miracle_open = FunBuildController:call("getInstance"):getProperty("building_Miracle_open")
    local buildType = self.m_info:getProperty('type')
    local level = self.m_info:getProperty('level')
    if(building_Miracle_open and FunBuildController:call("checkOpenUpstar", buildType))then
        local MaxBuildLv = GlobalData:call("shared"):getProperty("MaxBuildLv")
        if(level < MaxBuildLv) then
            descLabel:setString(_lang(self.m_info:getProperty('description')));
        else
            descLabel:setString(_lang(self.m_info:getProperty('starDescription')));
        end
    else
        descLabel:setString(_lang(self.m_info:getProperty('description')));
    end

    scrollNode:addChild(descLabel)
    scrollNode:setContentSize(descLabel:getContentSize())
    scrollNode:setPositionY(scrollView:getViewSize().height-scrollNode:getContentSize().height)
    scrollView:updateInset()
end

function NCFunbuildView:createContentScrollView()
    -- 内容
    self.m_scrollView = CCScrollView:create(self.ui.m_infoList:getContentSize())
    self.m_scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.ui.m_infoList:addChild(self.m_scrollView)
    self.m_contentNode = cc.Node:create()
    self.m_scrollView:addChild(self.m_contentNode)
end

function NCFunbuildView:updateContent()
    -- 更新内容
    local buildType = self.m_info:getProperty('type')
    local config = buildDetailConfig[tostring(buildType)]
    if not config then
        self.m_scrollView:setVisible(false)
        return
    end
    local viewSize = self.m_scrollView:getViewSize()
    local params = {
        parent = self.m_contentNode,
        buildInfo = self.m_info,
        viewSize = viewSize,
    }
    local height = config.func(params, config)
    local contentSize = cc.size(viewSize.width, height)
    self.m_scrollView:setContentSize(contentSize)
    self.m_contentNode:setPositionY(height)
    self.m_scrollView:setContentOffset(ccp(0, viewSize.height - contentSize.height));
end

function NCFunbuildView:onInfoBtnClick()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    if CCCommonUtilsForLua:isFunOpenByKey("building_opt2") then
        local dic = CCDictionary:create()
        dic:setObject(CCInteger:create(atoi(self.m_buildingKey)), "buildId")
        onFireEvent("open_BuildMoreInfoViewLua", dic)
    else
        local view = BuildMoreInfoView:call("create", atoi(self.m_buildingKey))
        PopupViewController:call("addPopupView", view)
    end
end

------------------cell配置--------------
local buildDetailFunc = {}

function buildDetailFunc.createNCHospital(params)
    -- 医院
    local curX = 30
    local curY = -25
    local buildInfo, parent = params.buildInfo, params.parent
    -- cell1 cell2 从上往下
    local para1 = tonumber(buildInfo:getProperty('para')[1]) or 0
    local cell1 = NCBuildResCell:create("science_icon.png", getLang("102215"), CC_CMDITOA(para1))
    parent:addChild(cell1)
    cell1:setPosition(ccp(curX, curY))
    curY = curY - _detailCellH

    local sum = ArmyController:call("getInstance"):call("getMaxNumByType",TREAT_ARMY)
    local sumOri = ArmyController:call("getInstance"):call("getMaxNumByType",TREAT_ARMY, true)
    local addMsg = '+'..CC_CMDITOA(sum - sumOri)
    local cell2 = NCBuildResCell:create("science_icon.png", getLang("102217"), CC_CMDITOA(sumOri));
    cell2:setAddInfo(addMsg)
    cell2:showHelpBtn(getLang('102165'))
    parent:addChild(cell2)
    cell2:setPosition(ccp(curX, curY))
    curY = curY - _detailCellH
    return -curY
end

function buildDetailFunc.createNCCamp(params)
    -- 营地
    local curX = 30
    local curY = -25
    local buildInfo, parent = params.buildInfo, params.parent
    -- cell1 cell2 从上往下
    local treatNum = buildInfo:getProperty('para2')
    local speed = buildInfo:getProperty('para3')
    local tmpStr = CC_CMDITOA(speed).."%"
    --52227005=永夜军团士兵训练数量
    local cell1 = NCBuildResCell:create("science_icon.png", getLang("52227005"), CC_CMDITOA(treatNum))
    parent:addChild(cell1)
    cell1:setPosition(ccp(curX, curY))
    curY = curY-_detailCellH

    --52227006=永夜军团士兵训练速度
    if speed>0 then
        local cell2 = NCBuildResCell:create("science_icon.png", getLang("52227006"), tmpStr);
        parent:addChild(cell2)
        cell2:setPosition(ccp(curX, curY))
        curY = curY-_detailCellH
    end
    return -curY
end

function buildDetailFunc.createNCDialog(params, config)
    -- 文字
    local viewSize, parent = params.viewSize, params.parent
    local dialog = getLang(config.dialog)
    if GlobalDataCtr.checkIsGreenServer() and config.dialogGreen then
        dialog = getLang(config.dialogGreen)
    end
    local descLabel = cc.Label:createWithSystemFont("", "Helvetica", 22);
    -- descLabel:setColor(cc.c3b(242, 165, 87))
    descLabel:setDimensions(viewSize.width-10, 0)
    descLabel:setHorizontalAlignment(cc.TEXT_ALIGNMENT_CENTER)
    descLabel:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_CENTER)
    descLabel:setString(dialog)
    parent:addChild(descLabel)
    -- 适配
    local contentSize = descLabel:getContentSize()
    if contentSize.height<=viewSize.height then
        descLabel:setAnchorPoint(ccp(0.5, 0.5))
        descLabel:setPosition(ccp(viewSize.width/2, -viewSize.height/2))
        return viewSize.height
    else
        descLabel:setAnchorPoint(ccp(0.5, 1))
        descLabel:setPosition(ccp(viewSize.width/2, 0))
        return contentSize.height
    end
end

buildDetailConfig = {
    ['453000'] = {func = buildDetailFunc.createNCHospital}, -- 医院
    ['452000'] = {func = buildDetailFunc.createNCCamp}, -- 营地
    ['450000'] = {func = buildDetailFunc.createNCDialog, dialog = '52226931'}, -- 主城
    ['451000'] = {func = buildDetailFunc.createNCDialog, dialog = '52226932'}, -- 礼堂
    ['454000'] = {func = buildDetailFunc.createNCDialog, dialog = '52226935', dialogGreen = '52620250'}, -- 码头  
}

return NCFunbuildView