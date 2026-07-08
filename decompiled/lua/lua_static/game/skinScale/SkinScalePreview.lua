-- @Author:fenghaibin 
-- @Date: 2020-12-11
-- @Description: 皮肤缩放功能 预览页面
local SkinScalePreview = class("SkinScalePreview", PopupBaseView)

function SkinScalePreview:ctor(data)
    utils.getExtendClass( "Template_ui" ):create(self,"SkinScalePreview.ccbi",0,viewSize,true,
    {"onOKClick","onClickCancel"})
    self:initView(data)
end

function SkinScalePreview:initView(data)
    self.m_maxNum = 1
    self.m_minNum = 0.5
    self:setIsHDPanel(true)
    self:call("setModelLayerOpacity", 0)
    self.ui.m_titleTxt:setString(getLang('132146'))  --132146=预览
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_CancelBtn, getLang("682655"))       -- 682655=返回
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_okBtn, getLang("2000441"))       -- 2000441=保存
    self:getMgrIns():getRefreshPreviewEvent():add(self.closeSelf,self)
    -- CActivityPopupUIManager:call("onGetLuckdayNotify")
end

function SkinScalePreview:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.skinScale.SkinScaleMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function SkinScalePreview:closeSelf()
    PopupViewController:call("removePopupView", self)
end

function SkinScalePreview:onCleanup()
    self:getMgrIns():getRefreshPreviewEvent():remove(self.closeSelf,self)
    if not self.m_fromSave then
        SceneController:call("gotoScene", SCENE_ID_MAIN)
        PopupViewController:call("forceClearAll", true)
        self:getMgrIns():OpenView()
    end
end

function SkinScalePreview:onEnter()
end

function SkinScalePreview:onExit()
end

function SkinScalePreview:onOKClick()
    local dataScales = self:getMgrIns():getPreviewScale()
    if not self:checkModify(dataScales) then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("52092119")) --52092119=当前设置未有修改
        return
    end
    local function callback()
        self.m_fromSave = false
    end
    local view = Drequire("game.skinScale.SkinScaleConfirm"):create(dataScales, callback)
    PopupViewController:addPopupView(view)
    self.m_fromSave = true
end

function SkinScalePreview:onClickCancel()
    self:closeSelf()
end

function SkinScalePreview:checkModify(dataScales)
    local saveSkinScales = self:getMgrIns():getSaveSkinScales()
    if string.isNilOrEmpty(saveSkinScales) then
        local skinTbl = string.splitNSep(dataScales, '|;')
        for _,v in ipairs(skinTbl) do
            local scale = atoi(v[2])
            if scale < self.m_maxNum and scale >= self.m_minNum then
                return true
            end
        end
    elseif dataScales ~= saveSkinScales then
        return true
    end
    return false
end

return SkinScalePreview