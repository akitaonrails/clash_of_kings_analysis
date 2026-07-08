local PaoKuGameObjCom = class("PaoKuGameObjCom")
PaoKuGameObjCom.key_name = "PaoKuGameObjCom"

function PaoKuGameObjCom:init(obj, param)
    self.m_obj = obj
    self.m_param = param
    self.m_obj:setCom(self.key_name, self)
end

function PaoKuGameObjCom:getComName()
end

function PaoKuGameObjCom:recycle() 
end

function PaoKuGameObjCom:update() 
end

function PaoKuGameObjCom:getParam()
    return self.m_param
end

return PaoKuGameObjCom