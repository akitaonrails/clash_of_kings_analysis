-- @Author: tangwen
-- @Date:   2019-06-03 20:36:32
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-12-24 16:55:35

--[[
    描述:打开箱子动画
]]

local mysteryBoxOpen = class("mysteryBoxOpen",PopupBaseView)
utils.mysteryBoxOpen = mysteryBoxOpen

function mysteryBoxOpen:ctor( ... )
    self.m_call_back,self.m_spineRes,self.m_animaDuration = ...
    self.m_spineRes = self.m_spineRes or "MysteryBoxOpen_face"

    if type(self.m_spineRes) == "string" then
        self.m_skinname = self.m_spineRes
        self.m_atlasname = nil
    else
        self.m_skinname = self.m_spineRes[1] or self.m_spineRes["skinname"]
        self.m_atlasname = self.m_spineRes[2] or self.m_spineRes["atlasname"]
    end

    utils.getExtendClass( 'Template_ui' ):create(self,'mysteryBoxOpen.ccbi',0,nil,true)
    registerTouchHandler(self)

    self:call("setModelLayerDisplay", false)
    self:show(self.m_call_back)
end

function mysteryBoxOpen:show( call_back, ... )
    self.m_call_back = call_back
    if self:isResReady() then
        local spineObj = self.m_spineObj
        if not spineObj then
            spineObj = utils.createSpine(self.m_skinname,nil,self.m_atlasname)
            self.ui.m_bg:addChild(spineObj)
            self.m_spineObj = spineObj

            local ts = self.ui.m_bg:getContentSize()
            spineObj:setPosition(cc.p(ts.width/2,ts.height/2))
        end

        local spineComp = self.m_spineComp
        if not spineComp then
            spineComp = utils.getExtendClass("spineActFlow",true):create(spineObj)
            self.m_spineComp = spineComp
        end
        
        local args = {...}
        spineComp:play(function (  )
            self:closeSelf()
        end,false, table.isNilOrEmpty(args) and {"1open"} or args)
    else
        self:closeSelf()
    end
end

function mysteryBoxOpen:isResReady(  )
    if self.m_readyReady then
        return true
    end

    local ok = utils.isSpineResReady(self.m_skinname, self.m_atlasname)
    if ok then
        self.m_readyReady = ok
        return ok
    end

    return false
end

function mysteryBoxOpen:onTouchBegan(x, y)
    if not touchInside(self.ui.m_bg, x, y) then
        return true
    end

    return false
end

function mysteryBoxOpen:onTouchMoved(x, y)

end

function mysteryBoxOpen:onTouchEnded(x, y)
    if not touchInside(self.ui.m_bg, x, y) then
        self:closeSelf()
    end
end

function mysteryBoxOpen:closeSelf(  )
    local call_back = self.m_call_back
    PopupViewController:call("removePopupView", self)

    if call_back then
        call_back()
    end
end

return mysteryBoxOpen