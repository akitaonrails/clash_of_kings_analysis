--@author:MM
--@data:2017.03.06
--@desc:用来写入一些Node级的事件或支持。

--#pre
local Drequire = Drequire
local Dprint = Dprint
local EditorConfig = Drequire("Editor.EditorConfig")
local CustomUtility = Drequire("Editor.CustomUtility")
local type = type
local cc = cc

--#class
local NodeSmoker = {}

--#function
function NodeSmoker:registerNodeEvent(ui)
    local node = ui
    -- if ui.owner then
    --     node = ui.owner
    -- else
    --     node = ui
    -- end

    local function onNodeEvent(event)
        if event == "enter" then
            --auto manage node
            local auto_manage_node = node.owner and node.owner.m_auto_manage_node__
            if auto_manage_node then
                for _,v in ipairs(auto_manage_node) do
                    local _ = v.onEnter and v:onEnter()
                end
            end

            if node.onEnter then
                node:onEnter()
            end
        elseif event == "exit" then
            if node.onExit then
                node:onExit()
            end
        elseif event == "cleanup" then
            -- auto manage
            if node.owner then
                --auto event arr
                local auto_event_arr = node.owner.m_auto_event_arr__
                if auto_event_arr then
                    for _,v in ipairs(auto_event_arr) do
                        v:removeAll()
                    end

                    node.owner.m_auto_event_arr__ = nil
                end

                --auto manage node
                local auto_manage_node = node.owner.m_auto_manage_node__
                if auto_manage_node then
                    for _,v in ipairs(auto_manage_node) do
                        local _ = v.onCleanup and v:onCleanup()
                    end
                    node.owner.m_auto_manage_node__ = nil
                end
            end

            if node.owner.m_onCleanCalled__ then
                return
            end

            if node.owner.onCleanup then
                node.owner.onCleanup(node.owner)
                node.owner.m_onCleanCalled__ = true
                -- if the owner catch onCleanup then the ui no need forward onCleanup anyway
                return
            end

            if node.onCleanup then
                node:onCleanup()
            end
        end
    end

    ui.nodeccb:registerScriptHandler(onNodeEvent)
end

function NodeSmoker:forwardFunction(ui, funcName)
    if ui.owner and "function" == type(ui.owner[funcName]) then
        ui.owner[funcName](ui.owner)
    end
end

return NodeSmoker

