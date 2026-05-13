import localUnitTest from './LocalUnit.test';
import idGeneratorTest from './IdGenerator.test';
import homeDashboardViewModelTest from './HomeDashboardViewModel.test';
import aiTutorViewModelTest from './AITutorViewModel.test';

export default function testsuite() {
  localUnitTest();
  idGeneratorTest();
  homeDashboardViewModelTest();
  aiTutorViewModelTest();
}
