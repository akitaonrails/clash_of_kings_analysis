-- @Author:fenghaibin 
-- @Date: 2020-12-11
-- @Description: 皮肤缩放功能主页面

local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local SkinScaleView = class("SkinScaleView", PopupBaseView)
local Utils = Drequire('game.formationTrain.utils.Utils')

local SkinShow_Handler = {}
local MAXSKINNUM = 5
local SkinShowType = {
    tAura = 1,
    tCastle = 2,
    tCastleEffect = 3,
    tWings = 4,
    tTitle = 5,
}
-- 350177=光环
-- 350175=城堡
-- 350179=特效
-- 350176=翅膀
-- 9900938=称号
local typeNameId = {'350177', '350175','350179','350176','9900938'}
function SkinScaleView:ctor()
    local viewSize = nil
    utils.getExtendClass( "Template_ui" ):create(self,"SkinScaleView.ccbi",0,viewSize,true
    ,{'onClickBtnFaq','onClickPreview','onClickChangeSkin','onClickDesInfo','onClickSave', 'onClickBtnBack'})
    self:initView()
end

function SkinScaleView:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.skinScale.SkinScaleMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function SkinScaleView:initView()
    self:changeBg()
    self.m_maxNum = 1
    self.m_minNum = 0.5
    self.m_notScaleDesPosY = 0
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnPreview, getLang("132146"))       -- 132146=预览
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnChangeSkin, getLang("52092105"))      -- 52092105=更换装扮
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnDesInfo, getLang("52092106"))       -- 52092106=特权说明
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnSave, getLang("5200146"))       -- 5200146=保存
    LogController:sendBiEvent("SkinScaleEnterView")
    --scrollview
    self:initScrollView()

    self:getMgrIns():getRefreshViewEvent():add(self.updateView,self)
    self:getMgrIns():reqData()

    local isFree,endFreeTime = require("game.activity.SkinScaleFree.SkinScaleFreeMgr").getInstance():checkInFreeTime()
    if isFree then
        self.ui.m_btnDesInfo:setVisible(false)
        self.m_isInFreeTime = true
        local delayTime = endFreeTime and endFreeTime-getTimeStamp() or 0
        local tAct = cc.Sequence:create(utils.getDelayAction( delayTime > 0 and delayTime or 1, function (  )
            self.ui.m_btnDesInfo:setVisible(true)
            self.m_isInFreeTime = false
            self:getMgrIns():reqData()
        end ))
        self:runAction(tAct)
    end	
end

function SkinScaleView:initScrollView()
    --show
    local cellHeight = 108
    local height = 0
    for i = 1, MAXSKINNUM do
        local show = true
        local cell = self.ui['m_nodeCell'..i]
        --判断开关
        if i == SkinShowType.tTitle then
            show = isFunOpenByKey('city_title')
        end
        if show and cell then
            cell:setPositionY(height-cellHeight/2)
        else
            cell:setVisible(false)
        end
        height = height-cellHeight
    end
    self.m_scrollView = Utils.createScrollView(self.ui.m_nodeList)
    self.ui.m_allScNode:retain()
    self.ui.m_allScNode:removeFromParent()
    self.m_scrollView:addChild(self.ui.m_allScNode)
    self.ui.m_allScNode:release()
    self.ui.m_allScNode:setPositionY(-height)
    local viewSize = self.m_scrollView:getViewSize()
    self.m_scrollView:setContentSize(cc.size(viewSize.width, -height))
    Utils.reloadScrollView(self.m_scrollView)
end

function SkinScaleView:updateView()
    self.ui.m_allScNode:setVisible(true)
    local previewStr = self:getMgrIns():getPreviewScale()
    if string.isNilOrEmpty(previewStr) then
        previewStr = self:getMgrIns():getSaveSkinScales()
    else
        self.m_needMoveToMain = true
    end
    self.previewTbl = string.splitNSep(previewStr, '|;')
    local avatarShowTypeTbl = self:getMgrIns():getScaleSkinAvatarTypes()
    self.m_skinTbl = {}
    self.m_skinTbl[SkinShowType.tAura] = {}
    self.m_skinTbl[SkinShowType.tCastle] = {}
    self.m_skinTbl[SkinShowType.tCastleEffect] = {}
    self.m_skinTbl[SkinShowType.tWings] = {}
    self.m_skinTbl[SkinShowType.tTitle] = {}
    self.ui.m_skinNode:removeAllChildren()
    for _, v in pairs(avatarShowTypeTbl) do
        local hd = SkinShow_Handler[v]
        local _ = hd and hd(self)
    end

    self.m_sliderTbl = {}
    self.m_inputBoxTbl = {}
    for i = 1, MAXSKINNUM do
        self:initSliderBar(i)
        self:initInputBox(i)
        local skinTypeName = 'm_skinTypeName' .. i
        self.ui[skinTypeName]:setString(getLang(typeNameId[i]))
    end
end

function SkinScaleView:onEnter()
    UIComponent:call("showPopupView", 5)
    self.ui.m_labelTitle:setString(getLang("52092113")) --52092113=装扮自定义
end

function SkinScaleView:onExit()
end

function SkinScaleView:onClickBtnBack()
    PopupViewController:call("goBackPopupView")
end

function SkinScaleView:closeSelf()
    PopupViewController:call("removePopupView", self)
end

--前往世界
function SkinScaleView:onClickPreview()
    LogController:sendBiEvent("SkinScaleClickPreview")
    local point = WorldController:call("getInstance"):getProperty("selfPoint")
	local index = WorldController:call("getIndexByPoint", point)
	if SceneController:call("getCurrentSceneId") == SCENE_ID_WORLD then
		WorldMapView:call("instance"):call("gotoTilePoint", point)
	else
		SceneController:call("gotoScene", SCENE_ID_WORLD, false, true, index)
    end
    self.m_onGotoPreView = true
    self:getMgrIns():setPreviewScale(self.m_skinTbl)
    PopupViewController:call("forceClearAll", true)
    self:getMgrIns():OpenPreview()
end

function SkinScaleView:onCleanup()
    self:getMgrIns():getRefreshViewEvent():remove(self.updateView,self)
    if not self.m_onGotoPreView and not self.m_gotoMothCard then
        self:getMgrIns():setPreviewScale()
        if not self.m_onGotoChangeSkin then
            if self.m_skinTbl and self:checkModify() then
                local dataScales = self:getMgrIns():parseSkinScalesToStr(self.m_skinTbl)
                local view = Drequire("game.skinScale.SkinScaleConfirm"):create(dataScales)
                PopupViewController:addPopupView(view)
            end
        end
        if self.m_needMoveToMain then
            local layer = SceneController:call("getCurrentLayerByLevel", LEVEL_SCENE)
            if layer then
                layer:call("onMoveToBuild", FUN_BUILD_MAIN, true) 
                layer:call("stopShadow", FUN_BUILD_MAIN_CITY_ID)
            end
        end
    end
end

-- 初始化滑动条
function SkinScaleView:initSliderBar(idx)
    local nodeName = 'm_nodeSlider' .. tostring(idx)
    self.ui[nodeName]:removeAllChildren()
    local skinNode = self.m_skinTbl[idx]["skin"]

	local sliderW = 500
	local m_sliderBg = CCLoadSprite:call("createScale9Sprite", "PRO_diban03.png")
	m_sliderBg:setInsetBottom(5)
    m_sliderBg:setInsetLeft(5)
    m_sliderBg:setInsetRight(5)
    m_sliderBg:setInsetTop(5)
    m_sliderBg:setAnchorPoint(ccp(0.5,0.5))
    m_sliderBg:setPosition(ccp(sliderW/2, 25))
    m_sliderBg:setContentSize(CCSize(sliderW,18))

    local proSp = CCLoadSprite:call("createSprite","PRO_lvse.png")
    local thuSp = CCLoadSprite:call("createSprite","huadongtiao1.png")
    local slider = CCSliderBar:call("createSlider",m_sliderBg, proSp, thuSp)
    slider:setMinimumValue(0.5)
	slider:setMaximumValue(1.0)
    slider:call("setProgressScaleX", sliderW/proSp:getContentSize().width)
    proSp:setScaleY(3.5)
    proSp:setPositionY(31)
	slider:setTag(idx)
    slider:call("setLimitMoveValueEx", 20)

    self.ui[nodeName]:addChild(slider)
    if skinNode then
        local scaleNum = tonumber(self.m_skinTbl[idx]["scale"])
        slider:call("setValueForLua", scaleNum)
    else
        slider:call("setValueForLua", 1)
        slider:setEnabled(false)
    end
	local function valueChanged(pSender)
        self:callbackSlider(pSender)
    end
    slider:addHandleOfControlEvent(valueChanged, CCControlEventValueChanged)
    table.insert(self.m_sliderTbl, slider)
end

-- 滑动条回调
function SkinScaleView:callbackSlider(pSender)
    local tag = pSender:getTag()
    local slider = self.m_sliderTbl[tag]
    local editBox = self.m_inputBoxTbl[tag]
    local _count = string.format('%.2f', tostring(slider:getValue()))
    local num = math.max(math.min(_count, self.m_maxNum), self.m_minNum)
    local showPer = num * 100
    editBox:setText(tostring(showPer) .. '%')

    local scale9t4 = self.m_skinTbl[tag]['scale9t4']
    scale9t4 = scale9t4 or 1
    local skinNode = self.m_skinTbl[tag]["skin"]
    if skinNode then
        skinNode:setScale(num*scale9t4)
        self.m_skinTbl[tag]["scale"] = tostring(num)
    end
end

-- 初始化输入框
function SkinScaleView:initInputBox(idx)
    local nodeName = 'm_nodeInput' .. tostring(idx)
    self.ui[nodeName]:removeAllChildren()
    local slider = self.m_sliderTbl[idx]

    local _inputSize = self.ui[nodeName]:getContentSize()
    local skinNode = self.m_skinTbl[idx]["skin"]
	local _inputPic = CCLoadSprite:call("createScale9Sprite", "BG_danse01.png")
    _inputPic:setContentSize(_inputSize)
    _inputPic:setInsetBottom(1)
    _inputPic:setInsetTop(1)
    _inputPic:setInsetRight(1)
    _inputPic:setInsetLeft(1)
    _inputPic:setVisible(false)
    local inputBox = CCEditBox:create(_inputSize,_inputPic)
    inputBox:setInputMode(cc.EDITBOX_INPUT_MODE_NUMERIC)

    inputBox:setMaxLength(30)
    inputBox:setReturnType(cc.KEYBOARD_RETURNTYPE_DONE)
    inputBox:setPosition(ccp(_inputSize.width/2, _inputSize.height/2))
    inputBox:setFontColor(cc.c3b(236, 220, 170))
    inputBox:setTag(idx)
    inputBox:setEnabled(false)
    if skinNode then
        local _count = string.format('%.2f', tostring(slider:getValue()))
        local num = math.max(math.min(_count, self.m_maxNum), self.m_minNum)
        local showPer = num * 100
        inputBox:setText(tostring(showPer) .. '%')
        local scale9t4 = self.m_skinTbl[idx]['scale9t4']
        if scale9t4 then
            num = num*scale9t4
        end
        skinNode:setScale(num)
    else
        inputBox:setText("100%")
    end
	self.ui[nodeName]:addChild(inputBox)
    
    self.m_editLastTime = "0"--控制数字输出
	local function editCB (t,strEventName,pSender)  
        local tag = pSender:getTag()
        local editBox = self.m_inputBoxTbl[tag]
        local slider = self.m_sliderTbl[tag]
        if tostring(strEventName) == "began" then
        elseif tostring(strEventName) == "ended" then
        elseif tostring(strEventName) == "return" then
            if string.isNilOrEmpty(editBox:getText()) or tonumber(editBox:getText()) == nil then
                editBox:setText(self.m_maxNum)
                slider:setValue(self.m_maxNum)
            else
                local editStr = string.format('%.2f', editBox:getText())
                local num = tonumber(editStr)
                num = math.max(math.min(num, self.m_maxNum), self.m_minNum)
                slider:setValue(num)
                local showPer = num * 100
                editBox:setText(tostring(showPer) .. '%')
            end
        end
    end
    inputBox:registerScriptEditBoxHandler(editCB) 
    table.insert(self.m_inputBoxTbl, inputBox)
end

function SkinScaleView:onClickBtnFaq()
	local params = {}
    params.title = getLang("52092114")
    params.info = self.m_isInFreeTime and getLang("9461708") or getLang("52092115")    --52092115=装扮自定义：
    local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
    PopupViewController:addPopupView(view)
end

--替换配置背景图
function SkinScaleView:changeBg()
    local picName = 'LiBao_kongdituhalifa_default_view_v4.png'
    local popImg = 'LiBao_kongdituhalifa_default.plist'
    if isAndroid() then
        picName = 'LiBao_kongdituhalifa_default_a_view_v4.png'
        popImg = 'LiBao_kongdituhalifa_default_a.plist'
    end
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "lua/"
    local resFile = string.join("", rootPath, "resources/", popImg)
    if cc.FileUtils:getInstance():isFileExist(resFile) then
        loadLuaResource(resFile)
        local sf = CCLoadSprite:call("getSF", picName)
        if sf then
            self.ui.m_castleBg:setSpriteFrame(sf)
        end
    end
end

function SkinScaleView:getOffsetPos(skinName)
    local pos_x = 0
    local pos_y = 0
    local config = AvatarController:getInstance():getAvatarConfigData(skinName)
    local skeletoncnt = tonumber(config["skeletoncnt"]) or 0
    if skeletoncnt > 0 then
        local info = config["skeleton1"]
        local tbl = string.split(info, ",")
        if #tbl > 3 then
            pos_x = atoi(tbl[4])
            pos_y = atoi(tbl[5])
        end
    end
    return ccp(pos_x, pos_y)
end

function SkinScaleView:isHaveSkeleton(skinName)
    local config = AvatarController:getInstance():getAvatarConfigData(skinName)
    if config and atoi(config.skeletoncnt)>0 then
        return true
    end
    return false
end

function SkinScaleView:isCanScale(status)
    local isForever = luaXmlController:getPropByIdGroup('status', tostring(status), 'isForever')
    if string.isNilOrEmpty(isForever) or isForever == '0' then
        return false
    end
    local addPic = luaXmlController:getPropByIdGroup('status', tostring(status), 'addPic')
    if not string.isNilOrEmpty(addPic) then
        local tbl = string.split(addPic, '|')
        for _,v in ipairs(tbl) do
            local offsetTbl = string.split(v, ':')
            if offsetTbl and #offsetTbl > 1 then
                local posTbl = string.split(offsetTbl[2], ',')
                if posTbl and #posTbl == 2 then
                    return false
                end
            end
        end
    end
    return true
end

function SkinScaleView:getPreviewScaleByStatus(id)
    if table.isNilOrEmpty(self.previewTbl) then
        return '1'
    end
    local info = table.find(self.previewTbl, function (cur)
        return cur[1] == tostring(id)
    end)
    return info and info[2] or '1'
end

function SkinScaleView:onClickChangeSkin()
	local AvatarViewEx = Drequire("game.avatar.AvatarViewEx")
    local view = AvatarViewEx.create()
    self.m_onGotoChangeSkin = true
    PopupViewController:call("removeAllPopupView")
    PopupViewController:call("addPopupInView", view)
end

function SkinScaleView:onClickSave()
    if not self:checkModify() then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("52092119")) --52092119=当前设置未有修改
        return
    end
    local dataScales = self:getMgrIns():parseSkinScalesToStr(self.m_skinTbl)
    local view = Drequire("game.skinScale.SkinScaleConfirm"):create(dataScales)
    PopupViewController:addPopupView(view)
end

function SkinScaleView:onClickDesInfo()
	local params = {}
    params.title = getLang("52092106") --52092106=特权说明
    params.info = getLang("52092116")
    local function callback()
        self.m_gotoMothCard = false
    end
    self.m_gotoMothCard = true
    local view = Drequire("game.skinScale.SkinScaleDesView"):create(params, callback)
    PopupViewController:addPopupView(view)
    LogController:sendBiEvent("SkinScaleClickDesInfo")
end

function SkinScaleView:checkModify()
    local dataScales = self:getMgrIns():parseSkinScalesToStr(self.m_skinTbl)
    local saveSkinScales = self:getMgrIns():getSaveSkinScales()
    if string.isNilOrEmpty(saveSkinScales) then
        for _,v in ipairs(self.m_skinTbl) do
            local scale = atoi(v["scale"])
            if scale < self.m_maxNum and scale >= self.m_minNum then
                return true
            end
        end
    elseif dataScales ~= saveSkinScales then
        return true
    end
    return false
end

SkinShow_Handler[AvatarType_Aura] = function(self)
    local actStatusAura = AvatarController:call("getActiveStatusByType", AvatarType_Aura)
    if actStatusAura <= 0 then
        return 
    end
    if not self:isCanScale(actStatusAura) then
        self.ui.m_notScaleDes1:setVisible(true)
        self.ui.m_notScaleDes1:setPositionY(self.m_notScaleDesPosY)
        self.ui.m_notScaleDes1:setString(getLang('52092111'))   --52092111=当前光环装扮无法自定义
        self.m_notScaleDesPosY = self.m_notScaleDesPosY + 30
        return
    end
    local ainfo = AvatarController:getInstance():call("getAvatarInfoByStatusId", actStatusAura)
    if not ainfo then return end
    local skinName = ainfo:call("getOutCastleConfigName")
    local avatarShow = Drequire("game.avatar.AvatarFaceShowView").new(skinName)
    if self:isHaveSkeleton(skinName) and avatarShow then
        local pos = self:getOffsetPos(skinName)
        avatarShow:setPosition(pos)
        self.ui.m_skinNode:addChild(avatarShow)
        self.m_skinTbl[SkinShowType.tAura]["skin"] = avatarShow
        self.m_skinTbl[SkinShowType.tAura]["status_id"] = actStatusAura
        local scale = self:getPreviewScaleByStatus(actStatusAura)
        self.m_skinTbl[SkinShowType.tAura]["scale"] = scale
    end
end

SkinShow_Handler[AvatarType_Castle] = function(self)
    local actStatusCastle = AvatarController:call("getActiveStatusByType", AvatarType_Castle)
    if actStatusCastle <= 0 or not self:isCanScale(actStatusCastle) then
        self.ui.m_notScaleDes2:setVisible(true)
        self.ui.m_notScaleDes2:setPositionY(self.m_notScaleDesPosY)
        self.ui.m_notScaleDes2:setString(getLang('52092109'))   --52092109=当前城堡装扮无法自定义
        self.m_notScaleDesPosY = self.m_notScaleDesPosY + 30
    elseif actStatusCastle > 0 then
        local actStatusWings = AvatarController:call("getActiveStatusByType", AvatarType_Wings)
        if actStatusWings > 0 then
            local groupCityStatusId = self:getMgrIns():tryGetGroupCityStatus(actStatusCastle, actStatusWings)
            if groupCityStatusId > 0 then
                actStatusCastle = groupCityStatusId
            end
        end
        local ainfo = AvatarController:getInstance():call("getAvatarInfoByStatusId", actStatusCastle)
        if not ainfo then return end
        local skinName = ainfo:call("getOutCastleConfigName")
        local avatarShow = Drequire("game.avatar.AvatarFaceShowView").new(skinName)
        if self:isHaveSkeleton(skinName) and avatarShow then
            local pos = self:getOffsetPos(skinName)
            avatarShow:setPosition(pos)
            self.ui.m_skinNode:addChild(avatarShow)
            self.m_skinTbl[SkinShowType.tCastle]["skin"] = avatarShow
            self.m_skinTbl[SkinShowType.tCastle]["status_id"] = actStatusCastle
            local scale = self:getPreviewScaleByStatus(actStatusCastle)
            self.m_skinTbl[SkinShowType.tCastle]["scale"] = scale
            local scale9t4 = ainfo:call('getScale9t4')
            self.m_skinTbl[SkinShowType.tCastle]["scale9t4"] = scale9t4
            return
        end
    end
    local defCastle = 'face_defCastle_out'
    local avatarShow = Drequire("game.avatar.AvatarFaceShowView"):create(defCastle)
    avatarShow:setPosition(ccp(120, 0))
    self.ui.m_skinNode:addChild(avatarShow)
end

SkinShow_Handler[AvatarType_CastleEffect] = function(self)
    local actStatusCastleEffect = AvatarController:call("getActiveStatusByType", AvatarType_CastleEffect)
    if actStatusCastleEffect <= 0 then
        return 
    end
    if not self:isCanScale(actStatusCastleEffect) then
        self.ui.m_notScaleDes3:setVisible(true)
        self.ui.m_notScaleDes3:setPositionY(self.m_notScaleDesPosY)
        self.ui.m_notScaleDes3:setString(getLang('52092112'))   --52092112=当前特效装扮无法自定义
        self.m_notScaleDesPosY = self.m_notScaleDesPosY + 30
        return
    end
    local ainfo = AvatarController:getInstance():call("getAvatarInfoByStatusId", actStatusCastleEffect)
    if not ainfo then return end
    local skinName = ainfo:call("getName")
    local avatarShow = Drequire("game.avatar.AvatarFaceShowView").new(skinName)
    if self:isHaveSkeleton(skinName) and avatarShow then
        local pos = self:getOffsetPos(skinName)
        avatarShow:setPosition(pos)
        self.ui.m_skinNode:addChild(avatarShow)
        self.m_skinTbl[SkinShowType.tCastleEffect]["skin"] = avatarShow
        self.m_skinTbl[SkinShowType.tCastleEffect]["status_id"] = actStatusCastleEffect
        local scale = self:getPreviewScaleByStatus(actStatusCastleEffect)
        self.m_skinTbl[SkinShowType.tCastleEffect]["scale"] = scale
    end
end

SkinShow_Handler[AvatarType_Wings] = function(self)
    local actStatusWings = AvatarController:call("getActiveStatusByType", AvatarType_Wings)
    if actStatusWings <= 0 or not self:isCanScale(actStatusWings) then
        local starLv = FunBuildController:call("getMainCityHonorLv")
        if actStatusWings <= 0 and starLv == 0 then
            return 
        end
        self.ui.m_notScaleDes4:setVisible(true)
        self.ui.m_notScaleDes4:setPositionY(self.m_notScaleDesPosY)
        self.ui.m_notScaleDes4:setString(getLang('52092110'))   --52092110=当前翅膀装扮无法自定义
        self.m_notScaleDesPosY = self.m_notScaleDesPosY + 30
        return
    end
    local actStatusCastle = AvatarController:call("getActiveStatusByType", AvatarType_Castle)
    if actStatusCastle > 0 then
        local groupCityStatusId = self:getMgrIns():tryGetGroupCityStatus(actStatusCastle, actStatusWings)
        if groupCityStatusId > 0 then
            return
        end
    end
    local ainfo = AvatarController:getInstance():call("getAvatarInfoByStatusId", actStatusWings)
    if not ainfo then return end
    local skinName = ainfo:call("getName")
    local avatarShow = Drequire("game.avatar.AvatarFaceShowView").new(skinName)
    if self:isHaveSkeleton(skinName) and avatarShow then
        local pos = self:getOffsetPos(skinName)
        avatarShow:setPosition(pos)
        self.ui.m_skinNode:addChild(avatarShow)
        self.m_skinTbl[SkinShowType.tWings]["skin"] = avatarShow
        self.m_skinTbl[SkinShowType.tWings]["status_id"] = actStatusWings
        local scale = self:getPreviewScaleByStatus(actStatusWings)
        self.m_skinTbl[SkinShowType.tWings]["scale"] = scale
    end
end

SkinShow_Handler[AvatarType_Title] = function(self)
    local actStatusTitle = AvatarController:call("getActiveStatusByType", AvatarType_Title)
    if actStatusTitle <= 0 or not self:isCanScale(actStatusTitle) then
        if actStatusTitle <= 0 then
            return 
        end
        self.ui.m_notScaleDes5:setVisible(true)
        self.ui.m_notScaleDes5:setPositionY(self.m_notScaleDesPosY)
        self.ui.m_notScaleDes5:setString(getLang('52092110'))   --52092110=当前翅膀装扮无法自定义
        self.m_notScaleDesPosY = self.m_notScaleDesPosY + 30
        return
    end

    local ainfo = AvatarController:getInstance():call("getAvatarInfoByStatusId", actStatusTitle)
    if not ainfo then return end
    local skinName = ainfo:call("getName")
    local avatarShow = Drequire("game.avatar.AvatarFaceShowView").new(skinName)
    if avatarShow then
        local parent = cc.Node:create()
        parent:addChild(avatarShow)
        AvatarController:getInstance():adjustNodeByConfig(skinName, avatarShow)
        -- 初始位置
        parent:setPositionX(128)
        parent:setPositionY(128-44)
        self.ui.m_skinNode:addChild(parent)
        self.m_skinTbl[SkinShowType.tTitle]["skin"] = parent
        self.m_skinTbl[SkinShowType.tTitle]["status_id"] = actStatusTitle
        local scale = self:getPreviewScaleByStatus(actStatusTitle)
        self.m_skinTbl[SkinShowType.tTitle]["scale"] = scale
    end
end

return SkinScaleView