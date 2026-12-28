package ;

import tink.testrunner.*;
import tink.unit.*;

class RunTests {
  static function main() {
    
    Runner.run(TestBatch.make([
      new cases.EnumAbstractTest(),
      new cases.FieldDocTest(),
    ])).handle(Runner.exit);
  }
  
}

