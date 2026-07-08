--[[ 
    引导：永夜城前置
    @author: Awen
    @date: 2021-06-07
 ]]
local GuideEternalNightDialog = class("GuideEternalNightDialog", function() return PopupBaseView:create() end)

function GuideEternalNightDialog.create(data)
    CCLoadSprite:call("loadDynamicResourceByName", "GuideEternalNight_face")
    local view = GuideEternalNightDialog.new()
    Drequire("game.guide.GuideEternalNightDialog_ui"):create(view, 0)
    view:initView(data)
    return view
end

function GuideEternalNightDialog:initView(data)
    registerTouchHandler(self)
    self:call("setModelLayerOpacity", 0)

    if data then
        local para = data:valueForKey("para"):getCString()
        local paraList = string.split(para, "|")
        local type = atoi(paraList[1]) or 1
        self.ui["m_node" .. type]:setVisible(true) 
        if #paraList == 3 then
            self.ui["m_labelText" .. type]:setString(getLang(paraList[2], paraList[3]))
        else
            self.ui["m_labelText" .. type]:setString(getLang(paraList[2]))
        end
    end
end

-------------------------------------------------------------- 
function GuideEternalNightDialog:onTouchBegan(x, y)
    return true
end

function GuideEternalNightDialog:onTouchMoved(x, y)
end

function GuideEternalNightDialog:onTouchEnded(x, y)
    if not isTouchInsideVis(self.ui.m_sprBg, x, y) then
        self:closeSelf()
    end
end

return GuideEternalNightDialog