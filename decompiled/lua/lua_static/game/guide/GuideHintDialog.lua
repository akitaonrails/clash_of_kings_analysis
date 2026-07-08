--[[ 
    引导：提示语
    @author: Awen
    @date: 2021-06-07
 ]]
local GuideHintDialog = class("GuideHintDialog", function() return PopupBaseView:create() end)

function GuideHintDialog.create(data)
    local view = GuideHintDialog.new()
    Drequire("game.guide.GuideHintDialog_ui"):create(view, 0)
    view:initView(data)
    return view
end

function GuideHintDialog:initView(data)
    registerTouchHandler(self)
    self:call("setModelLayerOpacity", 0)

    if data then
        local para = data:valueForKey("para"):getCString()
        local paraList = string.split(para, "|")
        if #paraList == 2 then
            self.ui.m_labelText:setString(getLang(paraList[1], paraList[2]))
        else
            self.ui.m_labelText:setString(getLang(paraList[1]))
        end
    end
end

-------------------------------------------------------------- 
function GuideHintDialog:onTouchBegan(x, y)
    return true
end

function GuideHintDialog:onTouchMoved(x, y)
end

function GuideHintDialog:onTouchEnded(x, y)
    if not isTouchInsideVis(self.ui.m_sprBg, x, y) then
        self:closeSelf()
    end
end

return GuideHintDialog